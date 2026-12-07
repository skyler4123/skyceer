# frozen_string_literal: true

require "yaml"
require "digest"

module Ai
  module Chat
    # Reads the chatbot corpus allowlist and produces a stable manifest for the
    # knowledge sync. The corpus is the only source the assistant answers from.
    class CorpusManifest
      DEFAULT_ROOT = Rails.root.join("docs/chatbot")
      MAX_BYTES = 1_048_576

      class FileTooLarge < StandardError; end

      Entry = Struct.new(
        :path, :absolute_path, :sha256, :byte_size, :title, :source_label,
        keyword_init: true
      )

      class << self
        def version(root: DEFAULT_ROOT)
          manifest(root).fetch("version", 0).to_i
        end

        def entries(root: DEFAULT_ROOT)
          root = Pathname.new(root)
          ingest = manifest(root)
          included = Array(ingest["include"]).flat_map { |glob| Dir.glob(root.join(glob)) }
          excluded = Array(ingest["exclude"]).flat_map { |glob| Dir.glob(root.join(glob)) }
          paths = (included - excluded)
            .select { |path| File.file?(path) && path.end_with?(".md") }
            .map { |path| Pathname.new(path) }
            .uniq
            .sort_by { |path| path.relative_path_from(root).to_s }

          paths.map { |path| build_entry(root, path) }
        end

        private

        def manifest(root)
          YAML.safe_load(
            File.read(Pathname.new(root).join("_meta/ingest.yml")),
            permitted_classes: [ Date, Time ],
            aliases: false
          ) || {}
        end

        def build_entry(root, path)
          relative = path.relative_path_from(root).to_s
          byte_size = File.size(path)
          raise FileTooLarge, relative if byte_size >= MAX_BYTES

          front_matter = parse_front_matter(path)
          title = front_matter["title"].presence || path.basename(".md").to_s
          source_label = [ front_matter["group"], front_matter["sidebar_item"] ]
            .compact_blank
            .join(" → ")
          source_label = title if source_label.blank?

          Entry.new(
            path: relative,
            absolute_path: path,
            sha256: Digest::SHA256.file(path).hexdigest,
            byte_size: byte_size,
            title: title,
            source_label: source_label
          )
        end

        def parse_front_matter(path)
          content = File.read(path)
          return {} unless content.start_with?("---")

          _empty, front, = content.split(/^---\s*$\n/, 3)
          return {} if front.blank?

          YAML.safe_load(front, permitted_classes: [ Date, Time ], aliases: false) || {}
        rescue Psych::Exception
          {}
        end
      end
    end
  end
end
