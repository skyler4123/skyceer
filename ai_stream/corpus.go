package main

import (
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"os"
	"path"
	"path/filepath"
	"sort"
	"strconv"
	"strings"
	"time"
)

// Document is one ingested markdown file. Path is relative to the corpus root
// with forward slashes. The parser understands exactly the front-matter shape
// the corpus contract allows: flat `key: value` lines, inline arrays
// `[a, b]`, single- or double-quoted scalars, and bare scalars. No block
// scalars, no nested maps. Anything else fails loudly at load time; the Ruby
// checker (bin/check_chatbot_docs) is the authoring guard.
type Document struct {
	Path        string
	ID          string
	Title       string
	Kind        string
	Group       string
	SidebarItem string
	Mobile      string
	Audience    []string
	Related     []string
	Sections    []string
	Purpose     string
	Labels      int
	Body        string
	Raw         string
}

// Corpus is the parsed documentation tree plus the manifest marker used by the
// development reload. It is immutable once loaded; a reload returns a new value.
type Corpus struct {
	Root      string
	Documents []Document
	Version   int
	Expected  map[string]int
	LoadedAt  time.Time

	signature string
}

type corpusManifest struct {
	Version  int
	Include  []string
	Exclude  []string
	Expected map[string]int
}

// maxPurposeRunes caps the catalog purpose sent to the selector. It is the
// routing signal for a document, so it is long enough to name the workflow
// a page belongs to without sending whole documents.
const maxPurposeRunes = 400

// purposeHeadings maps a document kind to the heading whose first
// paragraph is the catalog purpose (the selector's routing signal).
var purposeHeadings = map[string]string{
	"sidebar":     "## What is this page for?",
	"console":     "## What is this page for?",
	"coming-soon": "## What is this page for?",
	"mobile":      "## What is this page for?",
	"concept":     "## What is this concept for?",
	"task":        "## What is this task for?",
}

// LoadCorpus reads the ingest.yml allowlist and parses every matching document.
func LoadCorpus(root string) (*Corpus, error) {
	absolute, err := filepath.Abs(root)
	if err != nil {
		return nil, fmt.Errorf("resolve corpus root: %w", err)
	}

	manifest, err := loadManifest(filepath.Join(absolute, "_meta", "ingest.yml"))
	if err != nil {
		return nil, err
	}

	files, err := corpusFiles(absolute, manifest)
	if err != nil {
		return nil, err
	}
	if len(files) == 0 {
		return nil, fmt.Errorf("no documentation files match %s", filepath.Join(absolute, "_meta", "ingest.yml"))
	}

	documents := make([]Document, 0, len(files))
	for _, relative := range files {
		document, err := parseDocument(absolute, relative)
		if err != nil {
			return nil, err
		}
		documents = append(documents, document)
	}

	return &Corpus{
		Root:      absolute,
		Documents: documents,
		Version:   manifest.Version,
		Expected:  manifest.Expected,
		LoadedAt:  time.Now().UTC(),
		signature: corpusSignature(absolute),
	}, nil
}

// BaseDocuments are always in the prompt: the assistant rules, navigation map,
// glossary, and answer patterns. The label dictionary is excluded (it is ~22k
// tokens) and selected only when a question needs it.
func (c *Corpus) BaseDocuments() []Document {
	documents := make([]Document, 0, 4)
	for _, document := range c.Documents {
		if document.Kind == "root" && document.ID != "ui-labels" {
			documents = append(documents, document)
		}
	}

	return documents
}

// CatalogDocuments are the entries the selector chooses from: every documented
// screen, concept, and task, every FAQ file, and the label dictionary.
func (c *Corpus) CatalogDocuments() []Document {
	documents := make([]Document, 0, len(c.Documents))
	for _, document := range c.Documents {
		if document.ID == "ui-labels" {
			documents = append(documents, document)
			continue
		}

		switch document.Kind {
		case "sidebar", "console", "coming-soon", "mobile", "faq", "concept", "task":
			documents = append(documents, document)
		}
	}

	return documents
}

// ReloadIfChanged re-reads the tree when any file's path, size, or mtime moved.
// A broken edit keeps the last good corpus; the app logs the error. Development
// only (CHATBOT_RELOAD).
func (c *Corpus) ReloadIfChanged() (*Corpus, bool) {
	if corpusSignature(c.Root) == c.signature {
		return c, false
	}

	reloaded, err := LoadCorpus(c.Root)
	if err != nil {
		return c, false
	}

	return reloaded, true
}

func loadManifest(filename string) (*corpusManifest, error) {
	data, err := os.ReadFile(filename)
	if err != nil {
		return nil, fmt.Errorf("read %s: %w", filename, err)
	}

	manifest := &corpusManifest{Expected: map[string]int{}}
	block := ""

	for _, line := range strings.Split(string(data), "\n") {
		trimmed := strings.TrimSpace(line)
		if trimmed == "" || strings.HasPrefix(trimmed, "#") {
			continue
		}

		if len(line)-len(strings.TrimLeft(line, " ")) == 0 {
			key, value, ok := splitKeyValue(trimmed)
			if !ok {
				continue
			}

			block = ""
			if value == "" {
				block = key
				continue
			}

			if key == "version" {
				manifest.Version, _ = strconv.Atoi(unquoteScalar(value))
			}
			continue
		}

		switch block {
		case "include", "exclude":
			if !strings.HasPrefix(trimmed, "- ") {
				continue
			}
			item := unquoteScalar(strings.TrimSpace(trimmed[2:]))
			if block == "include" {
				manifest.Include = append(manifest.Include, item)
			} else {
				manifest.Exclude = append(manifest.Exclude, item)
			}
		case "expected":
			key, value, ok := splitKeyValue(trimmed)
			if !ok {
				continue
			}
			number, _ := strconv.Atoi(unquoteScalar(value))
			manifest.Expected[key] = number
		}
	}

	if len(manifest.Include) == 0 {
		return nil, fmt.Errorf("%s has no include globs", filename)
	}

	return manifest, nil
}

func corpusFiles(root string, manifest *corpusManifest) ([]string, error) {
	var files []string

	err := filepath.WalkDir(root, func(filename string, entry os.DirEntry, walkErr error) error {
		if walkErr != nil {
			return walkErr
		}
		if entry.IsDir() || !strings.HasSuffix(entry.Name(), ".md") {
			return nil
		}

		relative, err := filepath.Rel(root, filename)
		if err != nil {
			return err
		}
		relative = filepath.ToSlash(relative)

		if !matchesAny(manifest.Include, relative) || matchesAny(manifest.Exclude, relative) {
			return nil
		}

		files = append(files, relative)
		return nil
	})
	if err != nil {
		return nil, fmt.Errorf("scan %s: %w", root, err)
	}

	sort.Strings(files)
	return files, nil
}

// matchesAny implements the subset of Dir.glob the manifest uses: `**` spans
// zero or more path segments and each other segment uses path.Match syntax.
func matchesAny(globs []string, name string) bool {
	for _, glob := range globs {
		if matchGlob(glob, name) {
			return true
		}
	}

	return false
}

func matchGlob(pattern, name string) bool {
	return matchSegments(strings.Split(pattern, "/"), strings.Split(name, "/"))
}

func matchSegments(pattern, segments []string) bool {
	if len(pattern) == 0 {
		return len(segments) == 0
	}

	if pattern[0] == "**" {
		for index := 0; index <= len(segments); index++ {
			if matchSegments(pattern[1:], segments[index:]) {
				return true
			}
		}
		return false
	}

	if len(segments) == 0 {
		return false
	}

	matched, err := path.Match(pattern[0], segments[0])
	if err != nil || !matched {
		return false
	}

	return matchSegments(pattern[1:], segments[1:])
}

func corpusSignature(root string) string {
	hash := sha256.New()

	_ = filepath.WalkDir(root, func(filename string, entry os.DirEntry, walkErr error) error {
		if walkErr != nil || entry.IsDir() {
			return nil
		}

		info, err := entry.Info()
		if err != nil {
			return nil
		}

		relative, err := filepath.Rel(root, filename)
		if err != nil {
			return nil
		}

		fmt.Fprintf(hash, "%s|%d|%d\n", filepath.ToSlash(relative), info.Size(), info.ModTime().UnixNano())
		return nil
	})

	return hex.EncodeToString(hash.Sum(nil))
}

func parseDocument(root, relative string) (Document, error) {
	raw, err := os.ReadFile(filepath.Join(root, filepath.FromSlash(relative)))
	if err != nil {
		return Document{}, fmt.Errorf("read %s: %w", relative, err)
	}

	front, body, ok := splitFrontMatter(string(raw))
	if !ok {
		return Document{}, fmt.Errorf("%s has no YAML front matter", relative)
	}

	kind := front["kind"]
	if kind == "" {
		kind = "page"
	}

	id := front["id"]
	if id == "" {
		id = strings.TrimSuffix(path.Base(relative), ".md")
	}

	title := front["title"]
	if title == "" {
		title = id
	}

	labels, _ := strconv.Atoi(front["labels"])
	purpose := ""
	if heading, ok := purposeHeadings[kind]; ok {
		purpose = purposeFrom(body, heading)
	}

	return Document{
		Path:        relative,
		ID:          id,
		Title:       title,
		Kind:        kind,
		Group:       front["group"],
		SidebarItem: front["sidebar_item"],
		Mobile:      front["mobile"],
		Audience:    parseStringList(front["audience"]),
		Related:     parseStringList(front["related"]),
		Sections:    headingTitles(body),
		Purpose:     purpose,
		Labels:      labels,
		Body:        body,
		Raw:         string(raw),
	}, nil
}

func splitFrontMatter(raw string) (map[string]string, string, bool) {
	if !strings.HasPrefix(raw, "---\n") {
		return nil, "", false
	}

	rest := raw[len("---\n"):]
	end := strings.Index(rest, "\n---")
	if end < 0 {
		return nil, "", false
	}

	front := map[string]string{}
	for _, line := range strings.Split(rest[:end], "\n") {
		trimmed := strings.TrimSpace(line)
		if trimmed == "" || strings.HasPrefix(trimmed, "#") {
			continue
		}

		key, value, ok := splitKeyValue(trimmed)
		if !ok {
			continue
		}

		front[key] = unquoteScalar(value)
	}

	body := strings.TrimLeft(rest[end+len("\n---"):], "\n")

	return front, body, true
}

func splitKeyValue(line string) (string, string, bool) {
	index := strings.Index(line, ":")
	if index <= 0 {
		return "", "", false
	}

	return strings.TrimSpace(line[:index]), strings.TrimSpace(line[index+1:]), true
}

func unquoteScalar(value string) string {
	value = strings.TrimSpace(value)
	if len(value) < 2 {
		return value
	}

	switch {
	case strings.HasPrefix(value, "'") && strings.HasSuffix(value, "'"):
		return strings.ReplaceAll(value[1:len(value)-1], "''", "'")
	case strings.HasPrefix(value, "\"") && strings.HasSuffix(value, "\""):
		return strings.ReplaceAll(value[1:len(value)-1], "\\\"", "\"")
	default:
		return value
	}
}

func parseStringList(value string) []string {
	value = strings.TrimSpace(value)
	if value == "" {
		return nil
	}

	if strings.HasPrefix(value, "[") && strings.HasSuffix(value, "]") {
		value = strings.TrimSpace(value[1 : len(value)-1])
	}

	if value == "" {
		return nil
	}

	items := strings.Split(value, ",")
	result := make([]string, 0, len(items))
	for _, item := range items {
		item = unquoteScalar(item)
		if item != "" {
			result = append(result, item)
		}
	}

	return result
}

func headingTitles(body string) []string {
	titles := []string{}
	for _, line := range strings.Split(body, "\n") {
		if !strings.HasPrefix(line, "## ") {
			continue
		}
		titles = append(titles, strings.TrimSpace(line[len("## "):]))
	}

	return titles
}

func purposeFrom(body string, heading string) string {
	lines := strings.Split(body, "\n")
	started := false
	collected := []string{}

	for _, line := range lines {
		if !started {
			started = line == heading
			continue
		}

		if strings.HasPrefix(line, "## ") {
			break
		}
		collected = append(collected, line)
	}

	for _, paragraph := range strings.Split(strings.Join(collected, "\n"), "\n\n") {
		paragraph = strings.Join(strings.Fields(paragraph), " ")
		if paragraph == "" {
			continue
		}

		return truncateRunes(paragraph, maxPurposeRunes)
	}

	return ""
}

func truncateRunes(value string, length int) string {
	runes := []rune(value)
	if len(runes) <= length {
		return value
	}

	if length <= 3 {
		return string(runes[:length])
	}

	return string(runes[:length-3]) + "..."
}
