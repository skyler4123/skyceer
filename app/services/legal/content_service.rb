# frozen_string_literal: true

# Legal::ContentService — reads one published legal document (Privacy Policy
# or Terms of Service) from config/legal/{locale}/{privacy,terms}.md and
# returns its front matter + Markdown body for the Shell-First legal pages.
#
# Why files, not the DB: legal copy changes rarely, must be reviewable in
# diffs, and the version shown must always equal the version recorded in
# consent. The version returned here is the Ruby constant (the consent
# source); spec/models/consent_record_spec.rb guards that every file's
# front-matter version matches it.
class Legal::ContentService
  # --- Errors ---
  class Error < StandardError; end

  # --- Constants ---
  DEFAULT_LOCALE = "en"
  SEGMENTS = {
    "privacy_policy" => "privacy",
    "terms_of_service" => "terms"
  }.freeze
  FRONT_MATTER_PATTERN = /\A---\s*\n(.*?)\n---[ \t]*\n?(.*)\z/m

  def self.call(locale:, policy_key:)
    new(locale: locale, policy_key: policy_key).call
  end

  def initialize(locale:, policy_key:)
    @locale = normalize_locale(locale)
    @policy_key = policy_key.to_s
  end

  def call
    raise Error, "unknown policy: #{@policy_key.inspect}" unless SEGMENTS.key?(@policy_key)

    document = read_document(@policy_key)
    {
      policy_key: @policy_key,
      version: ConsentRecord::POLICY_VERSIONS.fetch(@policy_key),
      title: document[:front_matter].fetch("title"),
      effective: document[:front_matter].fetch("effective"),
      locale: @locale,
      other_title: read_document(other_policy_key)[:front_matter].fetch("title"),
      markdown: document[:body]
    }
  rescue KeyError => e
    raise Error, "legal document is missing front matter: #{e.message}"
  end

  private

  def normalize_locale(locale)
    code = locale.to_s
    PUBLISHED_LOCALES.map(&:to_s).include?(code) ? code : DEFAULT_LOCALE
  end

  def other_policy_key
    SEGMENTS.keys.find { |key| key != @policy_key }
  end

  def read_document(policy_key)
    path = Rails.root.join("config/legal", @locale, "#{SEGMENTS.fetch(policy_key)}.md")
    match = FRONT_MATTER_PATTERN.match(File.read(path))
    raise Error, "malformed legal document: #{path}" unless match

    { front_matter: YAML.safe_load(match[1]) || {}, body: match[2].strip }
  rescue Errno::ENOENT, Psych::SyntaxError => e
    raise Error, "unreadable legal document #{path}: #{e.message}"
  end
end
