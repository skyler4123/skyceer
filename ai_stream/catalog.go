package main

import (
	"sort"
	"strings"
)

const maxSelected = 5

const labelsPurpose = "English to Vietnamese labels shown in the product. " +
	"Use for questions about a label or its translation."

// Catalog is the routing surface the selector chooses from. It is built from
// corpus metadata (front matter, the human-written "What is this page for?"
// paragraph, and FAQ headings), never from a model.
type Catalog struct {
	Entries    []CatalogEntry
	byID       map[string]CatalogEntry
	promptText string

	corpusVersion int
	corpusFiles   int
	corpusRoots   int
}

type CatalogEntry struct {
	ID          string
	Title       string
	Kind        string
	Group       string
	SidebarPath string
	Purpose     string
	Questions   []string
	Document    *Document
}

type CatalogSummary struct {
	Version      int `json:"version"`
	Files        int `json:"files"`
	Roots        int `json:"roots"`
	Pages        int `json:"pages"`
	Concepts     int `json:"concepts"`
	Tasks        int `json:"tasks"`
	FAQ          int `json:"faq"`
	Labels       int `json:"labels"`
	Entries      int `json:"entries"`
	CatalogChars int `json:"catalog_chars"`
}

func BuildCatalog(corpus *Corpus) *Catalog {
	entries := make([]CatalogEntry, 0, len(corpus.CatalogDocuments()))

	for _, document := range corpus.CatalogDocuments() {
		document := document
		kind := entryKind(document)

		entries = append(entries, CatalogEntry{
			ID:          document.ID,
			Title:       document.Title,
			Kind:        kind,
			Group:       document.Group,
			SidebarPath: sidebarPath(document, kind),
			Purpose:     entryPurpose(document, kind),
			Questions:   entryQuestions(document, kind),
			Document:    &document,
		})
	}

	sort.SliceStable(entries, func(left, right int) bool {
		if kindRank(entries[left].Kind) != kindRank(entries[right].Kind) {
			return kindRank(entries[left].Kind) < kindRank(entries[right].Kind)
		}
		if entries[left].Group != entries[right].Group {
			return entries[left].Group < entries[right].Group
		}
		return entries[left].Title < entries[right].Title
	})

	byID := make(map[string]CatalogEntry, len(entries))
	for _, entry := range entries {
		byID[entry.ID] = entry
	}

	catalog := &Catalog{
		Entries:       entries,
		byID:          byID,
		corpusVersion: corpus.Version,
		corpusFiles:   len(corpus.Documents),
		corpusRoots:   len(corpus.BaseDocuments()),
	}
	catalog.promptText = catalog.buildPromptText()

	return catalog
}

// Fetch resolves ids in order, drops unknown ids, de-duplicates, and caps the
// selection so the answer prompt stays bounded.
func (c *Catalog) Fetch(ids []string) []CatalogEntry {
	entries := make([]CatalogEntry, 0, maxSelected)
	seen := map[string]bool{}

	for _, id := range ids {
		entry, ok := c.byID[id]
		if !ok || seen[id] {
			continue
		}

		seen[id] = true
		entries = append(entries, entry)

		if len(entries) == maxSelected {
			break
		}
	}

	return entries
}

func (c *Catalog) PromptText() string {
	return c.promptText
}

func (c *Catalog) Summary() CatalogSummary {
	summary := CatalogSummary{
		Version:      c.corpusVersion,
		Files:        c.corpusFiles,
		Roots:        c.corpusRoots,
		Entries:      len(c.Entries),
		CatalogChars: len(c.promptText),
	}

	for _, entry := range c.Entries {
		switch entry.Kind {
		case "page":
			summary.Pages++
		case "concept":
			summary.Concepts++
		case "task":
			summary.Tasks++
		case "faq":
			summary.FAQ++
		case "labels":
			summary.Labels++
		}
	}

	return summary
}

func (c *Catalog) buildPromptText() string {
	blocks := make([]string, 0, len(c.Entries))

	for _, entry := range c.Entries {
		lines := []string{"[" + entry.Kind + "] " + entry.ID + " | " + entry.Title + " | " + entry.SidebarPath}

		if entry.Purpose != "" {
			lines = append(lines, "use: "+entry.Purpose)
		}
		if len(entry.Questions) > 0 {
			lines = append(lines, "asks: "+strings.Join(entry.Questions, " | "))
		}

		blocks = append(blocks, strings.Join(lines, "\n"))
	}

	return strings.Join(blocks, "\n\n")
}

func entryKind(document Document) string {
	if document.ID == "ui-labels" {
		return "labels"
	}
	switch document.Kind {
	case "faq", "concept", "task":
		return document.Kind
	}

	return "page"
}

func sidebarPath(document Document, kind string) string {
	switch kind {
	case "labels":
		return "UI labels"
	case "faq":
		return "FAQ"
	case "concept":
		return "Concept"
	case "task":
		return "Task"
	}

	parts := make([]string, 0, 2)
	if document.Group != "" {
		parts = append(parts, document.Group)
	}
	if document.SidebarItem != "" {
		parts = append(parts, document.SidebarItem)
	}

	if len(parts) == 0 {
		return document.Title
	}

	return strings.Join(parts, " > ")
}

func entryPurpose(document Document, kind string) string {
	switch kind {
	case "labels":
		return labelsPurpose
	case "faq":
		return ""
	}

	return document.Purpose
}

func entryQuestions(document Document, kind string) []string {
	if kind != "faq" {
		return nil
	}

	return document.Sections
}

func kindRank(kind string) int {
	switch kind {
	case "page":
		return 0
	case "concept":
		return 1
	case "task":
		return 2
	case "faq":
		return 3
	case "labels":
		return 4
	}

	return 5
}
