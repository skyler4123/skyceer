# frozen_string_literal: true

# Routing catalog for the product documentation. This is built from the corpus
# metadata (front matter + the human-written "What is this page for?" paragraph
# + FAQ question headings), never from a model. The selector reads prompt_text
# and returns ids that this class resolves back to corpus documents.
module Chatbot
  class Catalog
    MAX_SELECTED = 5
    KIND_RANK = { page: 0, faq: 1, labels: 2 }.freeze
    LABELS_PURPOSE = "English to Vietnamese labels shown in the product. " \
                     "Use for questions about a label or its translation."

    Entry = Struct.new(
      :id,
      :title,
      :kind,
      :group,
      :sidebar_path,
      :purpose,
      :questions,
      :document,
      keyword_init: true
    )

    class << self
      def entries
        return build_entries if Rails.env.development?

        @entries ||= build_entries
      end

      def by_id
        return entries.index_by(&:id) if Rails.env.development?

        @by_id ||= entries.index_by(&:id)
      end

      def fetch(ids)
        Array(ids)
          .map(&:to_s)
          .filter_map { |id| by_id[id] }
          .uniq(&:id)
          .first(MAX_SELECTED)
      end

      def prompt_text
        return build_prompt_text if Rails.env.development?

        @prompt_text ||= build_prompt_text
      end

      def summary
        return build_summary if Rails.env.development?

        @summary ||= build_summary
      end

      def reset!
        @entries = nil
        @by_id = nil
        @prompt_text = nil
        @summary = nil
      end

      private

      def build_entries
        Chatbot::Corpus.catalog_documents.map do |document|
          kind = entry_kind(document)

          Entry.new(
            id: document.id,
            title: document.title,
            kind: kind,
            group: document.group,
            sidebar_path: sidebar_path(document, kind),
            purpose: purpose(document, kind),
            questions: kind == :faq ? document.sections : [],
            document: document
          )
        end.sort_by { |entry| [ KIND_RANK.fetch(entry.kind), entry.group.to_s, entry.title.to_s ] }
      end

      def entry_kind(document)
        return :labels if document.id == "ui-labels"
        return :faq if document.kind == "faq"

        :page
      end

      def sidebar_path(document, kind)
        case kind
        when :labels
          "UI labels"
        when :faq
          "FAQ"
        else
          [ document.group, document.sidebar_item ].compact_blank.join(" > ").presence || document.title
        end
      end

      def purpose(document, kind)
        case kind
        when :labels
          LABELS_PURPOSE
        when :faq
          nil
        else
          document.purpose
        end
      end

      def build_prompt_text
        entries.map do |entry|
          lines = [ "[#{entry.kind}] #{entry.id} | #{entry.title} | #{entry.sidebar_path}" ]
          lines << "use: #{entry.purpose}" if entry.purpose.present?
          lines << "asks: #{entry.questions.join(' | ')}" if entry.questions.any?
          lines.join("\n")
        end.join("\n\n")
      end

      def build_summary
        all_entries = entries

        {
          files: Chatbot::Corpus.documents.size,
          roots: Chatbot::Corpus.base_documents.size,
          pages: all_entries.count { |entry| entry.kind == :page },
          faq: all_entries.count { |entry| entry.kind == :faq },
          labels: all_entries.count { |entry| entry.kind == :labels },
          entries: all_entries.size,
          version: Chatbot::Corpus.version,
          catalog_chars: prompt_text.length
        }
      end
    end
  end
end
