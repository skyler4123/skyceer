package main

import (
	"os"
	"path/filepath"
	"slices"
	"strings"
	"testing"
	"time"
)

const testManifest = `# allowlist
version: 7

include:
  - "root.md"
  - "pages/**/*.md"
  - "concepts/*.md"
  - "tasks/*.md"
  - "faq/[0-9][0-9]_*.md"

exclude:
  - "README.md"
  - "_meta/**"

expected:
  screens: 1
  faq_files: 1
`

const testRootDoc = `---
id: rules
title: Assistant rules
kind: root
last_verified: '2026-12-09'
---

# Assistant rules

Always answer from the documentation.
`

const testPageDoc = `---
id: hr-shifts
title: 'HR: shifts & attendance'
kind: sidebar
group: HR
sidebar_item: Shifts
mobile: web-only
audience: [employee, manager]
labels: 2109
last_verified: '2026-12-09'
---

# HR: shifts & attendance

## What is this page for?

This is where shifts are planned
and attendance is reviewed.

A second paragraph is not the purpose.

## Where do I find it?

Open **HR** -> **Shifts**.
`

const testFAQDoc = `---
id: faq-start
title: Getting started
kind: faq
questions: 1
last_verified: '2026-12-09'
---

# Getting started

## How do I start?

Open the dashboard.
`

func writeCorpus(t *testing.T, files map[string]string) string {
	t.Helper()

	root := t.TempDir()
	for rel, content := range files {
		path := filepath.Join(root, filepath.FromSlash(rel))
		if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
			t.Fatalf("mkdir %s: %v", rel, err)
		}
		if err := os.WriteFile(path, []byte(content), 0o644); err != nil {
			t.Fatalf("write %s: %v", rel, err)
		}
	}

	return root
}

func testCorpusFiles() map[string]string {
	return map[string]string{
		"_meta/ingest.yml":   testManifest,
		"README.md":          "# Maintainer notes\n",
		"root.md":            testRootDoc,
		"pages/hr/shifts.md": testPageDoc,
		"faq/01_start.md":    testFAQDoc,
	}
}

func TestLoadCorpusUsesManifestAllowlist(t *testing.T) {
	corpus, err := LoadCorpus(writeCorpus(t, testCorpusFiles()))
	if err != nil {
		t.Fatalf("LoadCorpus: %v", err)
	}

	paths := make([]string, 0, len(corpus.Documents))
	for _, document := range corpus.Documents {
		paths = append(paths, document.Path)
	}

	want := []string{"faq/01_start.md", "pages/hr/shifts.md", "root.md"}
	if !slices.Equal(paths, want) {
		t.Fatalf("paths = %v, want %v", paths, want)
	}

	if corpus.Version != 7 {
		t.Fatalf("version = %d, want 7", corpus.Version)
	}

	if got := corpus.Expected["screens"]; got != 1 {
		t.Fatalf("expected screens = %d, want 1", got)
	}
}

func TestLoadCorpusParsesQuotedTitleAndInlineArrays(t *testing.T) {
	corpus, err := LoadCorpus(writeCorpus(t, testCorpusFiles()))
	if err != nil {
		t.Fatalf("LoadCorpus: %v", err)
	}

	document := corpus.Documents[1]
	if document.Title != "HR: shifts & attendance" {
		t.Fatalf("title = %q", document.Title)
	}
	if !slices.Equal(document.Audience, []string{"employee", "manager"}) {
		t.Fatalf("audience = %v", document.Audience)
	}
	if document.Labels != 2109 {
		t.Fatalf("labels = %d, want 2109", document.Labels)
	}
	if document.Group != "HR" || document.SidebarItem != "Shifts" || document.Mobile != "web-only" {
		t.Fatalf("routing fields = %+v", document)
	}
}

func TestLoadCorpusPurposeAndSections(t *testing.T) {
	corpus, err := LoadCorpus(writeCorpus(t, testCorpusFiles()))
	if err != nil {
		t.Fatalf("LoadCorpus: %v", err)
	}

	document := corpus.Documents[1]
	wantPurpose := "This is where shifts are planned and attendance is reviewed."
	if document.Purpose != wantPurpose {
		t.Fatalf("purpose = %q, want %q", document.Purpose, wantPurpose)
	}

	wantSections := []string{"What is this page for?", "Where do I find it?"}
	if !slices.Equal(document.Sections, wantSections) {
		t.Fatalf("sections = %v, want %v", document.Sections, wantSections)
	}

	if strings.HasPrefix(document.Body, "\n") {
		t.Fatal("body still starts with a blank line")
	}
}

func TestLoadCorpusPurposeTruncatesAt400Runes(t *testing.T) {
	longPurpose := strings.Repeat("word ", 120)
	page := strings.Replace(testPageDoc,
		"This is where shifts are planned\nand attendance is reviewed.",
		longPurpose, 1)

	corpus, err := LoadCorpus(writeCorpus(t, map[string]string{
		"_meta/ingest.yml":   testManifest,
		"root.md":            testRootDoc,
		"pages/hr/shifts.md": page,
		"faq/01_start.md":    testFAQDoc,
	}))
	if err != nil {
		t.Fatalf("LoadCorpus: %v", err)
	}

	document := corpus.Documents[1]
	if got := len([]rune(document.Purpose)); got != 400 {
		t.Fatalf("purpose runes = %d, want 400 (%q)", got, document.Purpose)
	}
	if !strings.HasSuffix(document.Purpose, "...") {
		t.Fatalf("purpose = %q, want omission marker", document.Purpose)
	}
}

func TestLoadCorpusCataloguesConceptAndTask(t *testing.T) {
	corpus, err := LoadCorpus(writeCorpus(t, map[string]string{
		"_meta/ingest.yml":           testManifest,
		"root.md":                    testRootDoc,
		"pages/hr/shifts.md":         testPageDoc,
		"concepts/specialization.md": catalogConcept,
		"tasks/specialize.md":        catalogTask,
	}))
	if err != nil {
		t.Fatalf("LoadCorpus: %v", err)
	}

	kinds := make(map[string]string, len(corpus.Documents))
	for _, document := range corpus.Documents {
		kinds[document.ID] = document.Kind
	}
	if kinds["concept-specialization"] != "concept" || kinds["task-specialize"] != "task" {
		t.Fatalf("kinds = %+v", kinds)
	}

	catalogued := make(map[string]bool)
	for _, document := range corpus.CatalogDocuments() {
		catalogued[document.ID] = true
		if document.ID == "concept-specialization" || document.ID == "task-specialize" {
			if document.Purpose == "" {
				t.Fatalf("purpose missing for %s", document.ID)
			}
		}
	}
	if !catalogued["concept-specialization"] || !catalogued["task-specialize"] {
		t.Fatalf("catalogued = %+v, want concept and task included", catalogued)
	}

	for _, document := range corpus.BaseDocuments() {
		if document.ID == "concept-specialization" || document.ID == "task-specialize" {
			t.Fatalf("base documents must not include %s", document.ID)
		}
	}
}

func TestLoadCorpusRejectsMissingFrontMatter(t *testing.T) {
	files := testCorpusFiles()
	files["pages/hr/broken.md"] = "# No front matter\n"

	_, err := LoadCorpus(writeCorpus(t, files))
	if err == nil {
		t.Fatal("expected an error for a document without front matter")
	}
	if !strings.Contains(err.Error(), "broken.md") {
		t.Fatalf("error = %v, want it to name broken.md", err)
	}
}

func TestLoadRepositoryCorpus(t *testing.T) {
	corpus, err := LoadCorpus("docs/chatbot")
	if err != nil {
		t.Fatalf("LoadCorpus(docs/chatbot): %v", err)
	}

	if len(corpus.Documents) < 100 {
		t.Fatalf("documents = %d, want the full corpus", len(corpus.Documents))
	}
	if corpus.Version < 11 {
		t.Fatalf("version = %d, want 11 or newer", corpus.Version)
	}

	titles := make(map[string]bool, len(corpus.Documents))
	for _, document := range corpus.Documents {
		titles[document.Title] = true
	}
	if !titles["HR: shifts & attendance"] {
		t.Fatal("the quoted title with a colon was not parsed")
	}

	catalogued := make(map[string]Document, len(corpus.Documents))
	for _, document := range corpus.CatalogDocuments() {
		catalogued[document.ID] = document
	}
	for _, id := range []string{"concept-dynamic-specialization", "task-create-a-specialized-kind"} {
		document, ok := catalogued[id]
		if !ok {
			t.Fatalf("%s is not catalogued for the selector", id)
		}
		if document.Purpose == "" {
			t.Fatalf("%s has no catalog purpose", id)
		}
	}
}

func TestLoadCorpusReloadOnChange(t *testing.T) {
	root := writeCorpus(t, testCorpusFiles())

	corpus, err := LoadCorpus(root)
	if err != nil {
		t.Fatalf("LoadCorpus: %v", err)
	}

	if _, changed := corpus.ReloadIfChanged(); changed {
		t.Fatal("reloaded an unchanged corpus")
	}

	edited := strings.Replace(testPageDoc, "HR: shifts & attendance", "HR: shift planner", 1)
	path := filepath.Join(root, "pages", "hr", "shifts.md")
	if err := os.WriteFile(path, []byte(edited), 0o644); err != nil {
		t.Fatalf("rewrite: %v", err)
	}
	future := time.Now().Add(2 * time.Second)
	if err := os.Chtimes(path, future, future); err != nil {
		t.Fatalf("chtimes: %v", err)
	}

	reloaded, changed := corpus.ReloadIfChanged()
	if !changed {
		t.Fatal("did not notice the edited document")
	}
	if reloaded.Documents[1].Title != "HR: shift planner" {
		t.Fatalf("title = %q", reloaded.Documents[1].Title)
	}
	if _, changed := reloaded.ReloadIfChanged(); changed {
		t.Fatal("reloaded twice without a change")
	}
}
