package main

import (
	"slices"
	"strings"
	"testing"
)

const catalogManifest = `version: 9
include:
  - "root.md"
  - "pages/**/*.md"
  - "concepts/*.md"
  - "tasks/*.md"
  - "faq/[0-9][0-9]_*.md"
  - "04-ui-labels.md"
exclude:
  - "_meta/**"
`

const catalogPageA = `---
id: a-page
title: Alpha Page
kind: sidebar
group: A Group
sidebar_item: Alpha
last_verified: '2026-12-09'
---

# Alpha Page

## What is this page for?

Manage alpha records.
`

const catalogPageZ = `---
id: z-page
title: Zeta Page
kind: sidebar
group: Z Group
sidebar_item: Zeta
last_verified: '2026-12-09'
---

# Zeta Page

## What is this page for?

Manage zeta records.
`

const catalogPageNoGroup = `---
id: lone-page
title: Lone Page
kind: sidebar
last_verified: '2026-12-09'
---

# Lone Page

## What is this page for?

A page without a sidebar group.
`

const catalogFAQ = `---
id: faq-start
title: Getting started
kind: faq
last_verified: '2026-12-09'
---

# Getting started

## How do I start?

Open the dashboard.

## What do I need first?

A company.
`

const catalogConcept = `---
id: concept-specialization
title: Specializing a record kind
kind: concept
related: [a-page]
last_verified: '2026-12-09'
---

# Specializing a record kind

## What is this concept for?

How a specialized kind is built from a standard record.

## The pattern

A category on an existing resource adds its own fields.
`

const catalogTask = `---
id: task-specialize
title: Create a specialized kind
kind: task
related: [concept-specialization]
last_verified: '2026-12-09'
---

# Create a specialized kind

## What is this task for?

Steps to create a specialized kind of an existing record.

## Steps

Create the category first.
`

const catalogLinkedPage = `---
id: linked-page
title: Linked Page
kind: sidebar
group: Authorization
sidebar_item: Linked
related: [concept-access-control]
last_verified: '2026-12-09'
---

# Linked Page

## What is this page for?

A page linked to the access concept.
`

const catalogAccessConcept = `---
id: concept-access-control
title: How roles and permissions work
kind: concept
related: [linked-page]
last_verified: '2026-12-09'
---

# How roles and permissions work

## What is this concept for?

How a role is used.
`

const catalogLabels = `---
id: ui-labels
title: UI labels
kind: root
labels: 3
last_verified: '2026-12-09'
---

# UI labels

| English | Vietnamese |
|---|---|
| Save | Lưu |
`

func catalogCorpus(t *testing.T) *Corpus {
	t.Helper()

	corpus, err := LoadCorpus(writeCorpus(t, map[string]string{
		"_meta/ingest.yml": catalogManifest,
		"root.md":          testRootDoc,
		"04-ui-labels.md":  catalogLabels,
		"pages/a.md":       catalogPageA,
		"pages/z.md":       catalogPageZ,
		"faq/01_start.md":  catalogFAQ,
	}))
	if err != nil {
		t.Fatalf("LoadCorpus: %v", err)
	}

	return corpus
}

func catalogCorpusWithSpecialization(t *testing.T) *Corpus {
	t.Helper()

	corpus, err := LoadCorpus(writeCorpus(t, map[string]string{
		"_meta/ingest.yml":           catalogManifest,
		"root.md":                    testRootDoc,
		"04-ui-labels.md":            catalogLabels,
		"pages/a.md":                 catalogPageA,
		"concepts/specialization.md": catalogConcept,
		"tasks/specialize.md":        catalogTask,
		"faq/01_start.md":            catalogFAQ,
	}))
	if err != nil {
		t.Fatalf("LoadCorpus: %v", err)
	}

	return corpus
}

func TestCatalogConceptAndTaskEntries(t *testing.T) {
	catalog := BuildCatalog(catalogCorpusWithSpecialization(t))

	concept := catalog.byID["concept-specialization"]
	if concept.Kind != "concept" {
		t.Fatalf("concept kind = %q, want concept", concept.Kind)
	}
	if concept.SidebarPath != "Concept" {
		t.Fatalf("concept sidebar path = %q, want Concept", concept.SidebarPath)
	}
	if concept.Purpose != "How a specialized kind is built from a standard record." {
		t.Fatalf("concept purpose = %q", concept.Purpose)
	}

	task := catalog.byID["task-specialize"]
	if task.Kind != "task" {
		t.Fatalf("task kind = %q, want task", task.Kind)
	}
	if task.SidebarPath != "Task" {
		t.Fatalf("task sidebar path = %q, want Task", task.SidebarPath)
	}
	if task.Purpose != "Steps to create a specialized kind of an existing record." {
		t.Fatalf("task purpose = %q", task.Purpose)
	}

	ids := make([]string, 0, len(catalog.Entries))
	for _, entry := range catalog.Entries {
		ids = append(ids, entry.ID)
	}
	want := []string{"a-page", "concept-specialization", "task-specialize", "faq-start", "ui-labels"}
	if !slices.Equal(ids, want) {
		t.Fatalf("ids = %v, want %v", ids, want)
	}

	prompt := catalog.PromptText()
	for _, wantLine := range []string{
		"[concept] concept-specialization | Specializing a record kind | Concept\nuse: How a specialized kind is built from a standard record.\nrelated: a-page",
		"[task] task-specialize | Create a specialized kind | Task\nuse: Steps to create a specialized kind of an existing record.\nrelated: concept-specialization",
	} {
		if !strings.Contains(prompt, wantLine) {
			t.Fatalf("prompt is missing:\n%s\n\nprompt:\n%s", wantLine, prompt)
		}
	}

	summary := catalog.Summary()
	if summary.Concepts != 1 || summary.Tasks != 1 {
		t.Fatalf("summary counts = %+v, want 1 concept and 1 task", summary)
	}
}

func catalogCorpusWithAccessControl(t *testing.T) *Corpus {
	t.Helper()

	corpus, err := LoadCorpus(writeCorpus(t, map[string]string{
		"_meta/ingest.yml":           catalogManifest,
		"root.md":                    testRootDoc,
		"04-ui-labels.md":            catalogLabels,
		"pages/a.md":                 catalogPageA,
		"pages/z.md":                 catalogPageZ,
		"pages/linked.md":            catalogLinkedPage,
		"concepts/access-control.md": catalogAccessConcept,
		"faq/01_start.md":            catalogFAQ,
	}))
	if err != nil {
		t.Fatalf("LoadCorpus: %v", err)
	}

	return corpus
}

func entryIDs(entries []CatalogEntry) []string {
	ids := make([]string, 0, len(entries))
	for _, entry := range entries {
		ids = append(ids, entry.ID)
	}

	return ids
}

func TestCatalogExpandCompanions(t *testing.T) {
	catalog := BuildCatalog(catalogCorpusWithAccessControl(t))

	t.Run("appends the concept when a selected page relates to it", func(t *testing.T) {
		entries := catalog.ExpandCompanions(catalog.Fetch([]string{"linked-page"}))
		if got, want := entryIDs(entries), []string{"linked-page", "concept-access-control"}; !slices.Equal(got, want) {
			t.Fatalf("ids = %v, want %v", got, want)
		}
	})

	t.Run("appends beyond the five-id selection cap without displacing", func(t *testing.T) {
		selected := catalog.Fetch([]string{"a-page", "z-page", "linked-page", "faq-start", "ui-labels"})
		entries := catalog.ExpandCompanions(selected)
		want := []string{"a-page", "z-page", "linked-page", "faq-start", "ui-labels", "concept-access-control"}
		if got := entryIDs(entries); !slices.Equal(got, want) {
			t.Fatalf("ids = %v, want %v", got, want)
		}
	})

	t.Run("leaves an existing selection unchanged", func(t *testing.T) {
		selected := catalog.Fetch([]string{"concept-access-control", "linked-page"})
		entries := catalog.ExpandCompanions(selected)
		if got, want := entryIDs(entries), []string{"concept-access-control", "linked-page"}; !slices.Equal(got, want) {
			t.Fatalf("ids = %v, want %v", got, want)
		}
	})

	t.Run("leaves unrelated selections unchanged", func(t *testing.T) {
		entries := catalog.ExpandCompanions(catalog.Fetch([]string{"z-page"}))
		if got, want := entryIDs(entries), []string{"z-page"}; !slices.Equal(got, want) {
			t.Fatalf("ids = %v, want %v", got, want)
		}
	})

	t.Run("is a no-op when the corpus has no concept doc", func(t *testing.T) {
		plain := BuildCatalog(catalogCorpus(t))
		entries := plain.ExpandCompanions([]CatalogEntry{{ID: "linked-page", Related: []string{"concept-access-control"}}})
		if got, want := entryIDs(entries), []string{"linked-page"}; !slices.Equal(got, want) {
			t.Fatalf("ids = %v, want %v", got, want)
		}
	})
}

func TestCatalogOrdersPagesFaqLabels(t *testing.T) {
	catalog := BuildCatalog(catalogCorpus(t))

	ids := make([]string, 0, len(catalog.Entries))
	for _, entry := range catalog.Entries {
		ids = append(ids, entry.ID)
	}

	want := []string{"a-page", "z-page", "faq-start", "ui-labels"}
	if !slices.Equal(ids, want) {
		t.Fatalf("ids = %v, want %v", ids, want)
	}
}

func TestCatalogSidebarPathFallsBackToTitle(t *testing.T) {
	corpus, err := LoadCorpus(writeCorpus(t, map[string]string{
		"_meta/ingest.yml": catalogManifest,
		"root.md":          testRootDoc,
		"pages/a.md":       catalogPageA,
		"pages/lone.md":    catalogPageNoGroup,
		"faq/01_start.md":  catalogFAQ,
		"04-ui-labels.md":  catalogLabels,
	}))
	if err != nil {
		t.Fatalf("LoadCorpus: %v", err)
	}

	entry := BuildCatalog(corpus).byID["lone-page"]
	if entry.SidebarPath != "Lone Page" {
		t.Fatalf("sidebar path = %q", entry.SidebarPath)
	}

	if groupEntry := BuildCatalog(corpus).byID["a-page"]; groupEntry.SidebarPath != "A Group > Alpha" {
		t.Fatalf("grouped sidebar path = %q", groupEntry.SidebarPath)
	}
}

func TestCatalogFAQQuestions(t *testing.T) {
	entry := BuildCatalog(catalogCorpus(t)).byID["faq-start"]

	want := []string{"How do I start?", "What do I need first?"}
	if !slices.Equal(entry.Questions, want) {
		t.Fatalf("questions = %v, want %v", entry.Questions, want)
	}
	if entry.Purpose != "" {
		t.Fatalf("faq purpose = %q, want empty", entry.Purpose)
	}
}

func TestCatalogFetchDropsUnknownAndCaps(t *testing.T) {
	files := map[string]string{
		"_meta/ingest.yml": catalogManifest,
		"root.md":          testRootDoc,
		"pages/a.md":       catalogPageA,
		"pages/z.md":       catalogPageZ,
		"faq/01_start.md":  catalogFAQ,
		"04-ui-labels.md":  catalogLabels,
	}
	for index := 0; index < 6; index++ {
		files["pages/extra"+string(rune('a'+index))+".md"] = strings.ReplaceAll(catalogPageA,
			"a-page", "extra-"+string(rune('a'+index)))
	}

	corpus, err := LoadCorpus(writeCorpus(t, files))
	if err != nil {
		t.Fatalf("LoadCorpus: %v", err)
	}

	entries := BuildCatalog(corpus).Fetch([]string{
		"a-page", "missing", "z-page", "faq-start", "ui-labels", "extra-a", "extra-b", "a-page",
	})

	if len(entries) != 5 {
		t.Fatalf("entries = %d, want 5", len(entries))
	}
	if entries[0].ID != "a-page" || entries[1].ID != "z-page" {
		t.Fatalf("order = %v", []string{entries[0].ID, entries[1].ID})
	}
}

func TestCatalogPromptTextFormat(t *testing.T) {
	prompt := BuildCatalog(catalogCorpus(t)).PromptText()

	for _, want := range []string{
		"[page] a-page | Alpha Page | A Group > Alpha\nuse: Manage alpha records.",
		"[faq] faq-start | Getting started | FAQ\nasks: How do I start? | What do I need first?",
		"[labels] ui-labels | UI labels | UI labels\nuse: English to Vietnamese labels shown in the product.",
	} {
		if !strings.Contains(prompt, want) {
			t.Fatalf("prompt is missing:\n%s\n\nprompt:\n%s", want, prompt)
		}
	}
}

func TestCatalogSummaryCounts(t *testing.T) {
	catalog := BuildCatalog(catalogCorpus(t))
	summary := catalog.Summary()

	if summary.Version != 9 || summary.Files != 5 || summary.Roots != 1 {
		t.Fatalf("summary = %+v", summary)
	}
	if summary.Pages != 2 || summary.FAQ != 1 || summary.Labels != 1 || summary.Entries != 4 {
		t.Fatalf("kind counts = %+v", summary)
	}
	if summary.CatalogChars != len(catalog.PromptText()) {
		t.Fatalf("catalog chars = %d, want %d", summary.CatalogChars, len(catalog.PromptText()))
	}
}
