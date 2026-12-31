package main

import (
	"strings"
	"testing"
)

func TestPromptAlwaysIncludesBaseDocuments(t *testing.T) {
	corpus := catalogCorpus(t)
	text := BuildPrompt(corpus, nil, false)

	if !strings.Contains(text, "Always answer from the documentation.") {
		t.Fatalf("base document missing:\n%s", text)
	}
	if !strings.Contains(text, "questions are recorded") {
		t.Fatal("reply rules missing the recording notice")
	}
	if strings.Contains(text, "docs/") || strings.Contains(text, ".md") || strings.Contains(text, "http") {
		t.Fatal("prompt leaks a file path or web address")
	}
}

func TestPromptAddsSelectedDocumentsWithHumanTitles(t *testing.T) {
	corpus := catalogCorpus(t)
	entries := BuildCatalog(corpus).Fetch([]string{"a-page"})

	text := BuildPrompt(corpus, entries, true)

	want := "## Documentation: Alpha Page (A Group > Alpha)"
	if !strings.Contains(text, want) {
		t.Fatalf("prompt missing %q:\n%s", want, text)
	}
	if !strings.Contains(text, "Manage alpha records.") {
		t.Fatal("prompt missing the page body")
	}
	if strings.Contains(text, "# Alpha Page") {
		t.Fatal("prompt still contains the document H1")
	}
}

func TestPromptPutsLabelsLast(t *testing.T) {
	corpus := catalogCorpus(t)
	entries := BuildCatalog(corpus).Fetch([]string{"ui-labels", "a-page"})

	text := BuildPrompt(corpus, entries, true)

	pageIndex := strings.Index(text, "## Documentation: Alpha Page")
	labelsIndex := strings.Index(text, "## Documentation: UI labels")
	if pageIndex < 0 || labelsIndex < 0 || pageIndex > labelsIndex {
		t.Fatalf("page at %d, labels at %d", pageIndex, labelsIndex)
	}
}

func TestPromptOrdersConceptTaskBeforeFaqAndLabels(t *testing.T) {
	corpus := catalogCorpusWithSpecialization(t)
	entries := BuildCatalog(corpus).Fetch([]string{
		"ui-labels", "faq-start", "task-specialize", "concept-specialization", "a-page",
	})

	text := BuildPrompt(corpus, entries, true)

	headings := []string{
		"## Documentation: Alpha Page",
		"## Documentation: Specializing a record kind (Concept)",
		"## Documentation: Create a specialized kind (Task)",
		"## Documentation: Getting started (FAQ)",
		"## Documentation: UI labels",
	}
	previous := -1
	for _, heading := range headings {
		index := strings.Index(text, heading)
		if index < 0 {
			t.Fatalf("prompt missing %q:\n%s", heading, text)
		}
		if index < previous {
			t.Fatalf("heading %q out of order:\n%s", heading, text)
		}
		previous = index
	}
}

func TestPromptAddsNoMatchNoteOnlyForQuestions(t *testing.T) {
	corpus := catalogCorpus(t)

	if strings.Contains(BuildPrompt(corpus, nil, false), "No product page was selected") {
		t.Fatal("no-match note added without a question")
	}
	if !strings.Contains(BuildPrompt(corpus, nil, true), "No product page was selected") {
		t.Fatal("no-match note missing for an unanswered question")
	}
}

func TestNoMatchNoteContinuesFollowUps(t *testing.T) {
	corpus := catalogCorpus(t)
	text := BuildPrompt(corpus, nil, true)

	if !strings.Contains(text, "already answered above") {
		t.Fatalf("no-match note does not continue follow-ups:\n%s", text)
	}
	if !strings.Contains(text, "continue that explanation") {
		t.Fatalf("no-match note does not continue follow-ups:\n%s", text)
	}
}

func TestPromptTruncatesAtMaxChars(t *testing.T) {
	original := maxPromptChars
	maxPromptChars = 300
	defer func() { maxPromptChars = original }()

	corpus := catalogCorpus(t)
	entries := BuildCatalog(corpus).Fetch([]string{"ui-labels"})

	text := BuildPrompt(corpus, entries, true)

	if len([]rune(text)) > 300 {
		t.Fatalf("prompt length = %d, want <= 300", len([]rune(text)))
	}
	if !strings.Contains(text, "Context shortened") {
		t.Fatal("truncated prompt has no omission marker")
	}
}

func TestPromptFallsBackToIdentityWithoutBaseDocuments(t *testing.T) {
	corpus, err := LoadCorpus(writeCorpus(t, map[string]string{
		"_meta/ingest.yml": catalogManifest,
		"pages/a.md":       catalogPageA,
	}))
	if err != nil {
		t.Fatalf("LoadCorpus: %v", err)
	}

	if text := BuildPrompt(corpus, nil, true); text != IdentityPrompt() {
		t.Fatalf("prompt = %q, want the identity fallback", text)
	}
}
