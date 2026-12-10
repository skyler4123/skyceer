# frozen_string_literal: true

require "yaml"

# Reader for the product documentation corpus that grounds AI Assistant → Chat.
#
# The only allowlist is ai_stream/docs/chatbot/_meta/ingest.yml: `_meta/**` and README.md
# are never ingested, so the model never sees route patterns or maintainer
# notes. Documents are parsed once per process (test/production); development
# re-reads them so a doc edit is visible without a restart.
#
# This class owns no retrieval and no provider state. Chatbot::Catalog turns the
# documents into routing entries, and Chatbot::Prompt composes the final text.
module Chatbot
  class Corpus
    ROOT = Rails.root.join("ai_stream/docs/chatbot")
    GLOB_FLAGS = File::FNM_PATHNAME | File::FNM_EXTGLOB
    PAGE_KINDS = %w[sidebar console coming-soon mobile].freeze
    CATALOG_KINDS = (PAGE_KINDS + %w[faq]).freeze

    Error = Class.new(StandardError)

    Document = Struct.new(
      :path,
      :id,
      :title,
      :kind,
      :group,
      :sidebar_item,
      :audience,
      :mobile,
      :body,
      :sections,
      :purpose,
      :labels,
      :raw,
      keyword_init: true
    )

    class << self
      def documents(root: ROOT)
        root = Pathname.new(root)

        return load_documents(root) if Rails.env.development?

        @documents ||= {}
        @documents[root.to_s] ||= load_documents(root)
      end

      # Always-on context: the assistant rules, navigation map, glossary, and
      # answer patterns. The label dictionary is deliberately excluded because
      # it is ~22k tokens and is selected only when a question needs it.
      def base_documents(root: ROOT)
        documents(root: root).select do |document|
          document.kind == "root" && document.id != "ui-labels"
        end
      end

      # Routing entries the selector chooses from: every documented screen,
      # every FAQ file, and the label dictionary.
      def catalog_documents(root: ROOT)
        documents(root: root).select do |document|
          CATALOG_KINDS.include?(document.kind) || document.id == "ui-labels"
        end
      end

      def version(root: ROOT)
        manifest(root).fetch("version")
      end

      def reset!
        @documents = nil
        @manifests = nil
      end

      private

      def load_documents(root)
        manifest = manifest(root)
        include_globs = Array(manifest["include"])
        exclude_globs = Array(manifest["exclude"])

        files = include_globs.flat_map do |glob|
          Dir.glob(root.join(glob).to_s, GLOB_FLAGS)
        end

        files = files.select { |file| File.file?(file) }
        files = files.map { |file| Pathname.new(file).relative_path_from(root).to_s }
        files = files.reject do |relative|
          exclude_globs.any? { |glob| File.fnmatch?(glob, relative, GLOB_FLAGS) }
        end
        files = files.uniq.sort

        raise Error, "No documentation files match #{root.join('_meta/ingest.yml')}" if files.empty?

        files.map { |relative| parse_document(root, relative) }
      end

      def manifest(root)
        path = Pathname.new(root).join("_meta/ingest.yml")
        raise Error, "Missing #{path}" unless path.file?

        return YAML.safe_load_file(path) || {} if Rails.env.development?

        @manifests ||= {}
        @manifests[path.to_s] ||= YAML.safe_load_file(path) || {}
      end

      def parse_document(root, relative)
        full_path = Pathname.new(root).join(relative)
        raw = File.read(full_path)
        match = raw.match(/\A---\s*\n(.*?)\n---\s*\n(.*)\z/m)

        raise Error, "#{relative} has no YAML front matter" if match.nil?

        front = YAML.safe_load(match[1], permitted_classes: [ Date, Time ]) || {}
        front = {} unless front.is_a?(Hash)
        body = match[2].sub(/\A\n+/, "")

        Document.new(
          path: relative,
          id: front["id"].presence || File.basename(relative, ".md"),
          title: front["title"].presence || front["id"].presence || File.basename(relative, ".md"),
          kind: front["kind"].presence || "page",
          group: front["group"],
          sidebar_item: front["sidebar_item"],
          audience: Array(front["audience"]),
          mobile: front["mobile"],
          body: body,
          sections: body.scan(/^## (.+)$/).flatten.map(&:strip),
          purpose: purpose_for(body, front["kind"]),
          labels: front["labels"],
          raw: raw
        )
      end

      def purpose_for(body, kind)
        return unless PAGE_KINDS.include?(kind.to_s)

        section = body[/^## What is this page for\?\s*\n(.*?)(?=^## |\z)/m, 1]
        return if section.blank?

        first_paragraph = section.split(/\n\s*\n/).first.to_s.squish
        first_paragraph.truncate(240)
      end
    end
  end
end
