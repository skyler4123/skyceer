# frozen_string_literal: true

# ConsentRecord — Atomic purpose: append-only evidence that a user accepted
# a policy version or granted/withdrew an optional consent purpose.
#
# Why it exists: Vietnam PDP Law 91/2025/QH15 requires consent to be
# verifiable/reproducible (see docs/PERSONAL_DATA_PROTECTION.md §4.1) — a
# browser flag is not evidence, this table is.
# How it works: rows are only ever inserted (accepted/granted/withdrawn);
# current state for a purpose is its latest row. Writes go through
# .record! / .record_signup_acceptances! with an idempotency key so retries
# (mobile, OAuth callbacks) cannot double-record.
# Main associations: belongs_to :user (optional — user_id is kept as an
# opaque tombstone after account erasure); belongs_to :company (optional).
class ConsentRecord < ApplicationRecord
  # --- Constants ---
  REQUIRED_POLICY_KEYS = %w[privacy_policy terms_of_service].freeze
  POLICY_VERSIONS = {
    "privacy_policy" => PRIVACY_POLICY_VERSION,
    "terms_of_service" => TERMS_POLICY_VERSION,
    "marketing" => PRIVACY_POLICY_VERSION
  }.freeze

  # --- Enums ---
  enum :action, CONSENT_ACTIONS, prefix: true

  # --- Associations ---
  belongs_to :user, optional: true
  belongs_to :company, optional: true

  # --- Validations ---
  validates :policy_key, presence: true, inclusion: { in: CONSENT_POLICY_KEYS }
  validates :policy_version, presence: true
  validates :locale, presence: true, inclusion: { in: PUBLISHED_LOCALES.map(&:to_s) }
  validates :source, presence: true, inclusion: { in: CONSENT_SOURCES }
  validates :idempotency_key, uniqueness: true, allow_nil: true

  # --- Public methods (class) ---
  class << self
    # Idempotently insert one consent event. Returns the existing row when
    # the idempotency key was already recorded.
    def record!(user:, policy_key:, action:, locale: "en", source: "web", company: nil, idempotency_key: nil)
      record = find_or_initialize_by(idempotency_key: idempotency_key) if idempotency_key.present?
      record ||= new
      return record if record.persisted?

      record.assign_attributes(
        user: user, company: company, policy_key: policy_key,
        policy_version: POLICY_VERSIONS[policy_key], locale: locale.to_s,
        action: action, source: source, idempotency_key: idempotency_key
      )
      record.save!
      record
    rescue ActiveRecord::RecordNotUnique
      find_by!(idempotency_key: idempotency_key)
    end

    # Record the two required policy acceptances (and marketing when opted
    # in) for a fresh account. Marketing is never granted by default.
    def record_signup_acceptances!(user, locale: "en", source: "web", marketing: false)
      REQUIRED_POLICY_KEYS.each do |policy_key|
        record!(
          user: user, policy_key: policy_key, action: :accepted, locale: locale, source: source,
          idempotency_key: "signup-#{user.id}-#{policy_key}-#{POLICY_VERSIONS.fetch(policy_key)}"
        )
      end
      return unless marketing

      record!(
        user: user, policy_key: "marketing", action: :granted, locale: locale, source: source,
        idempotency_key: "signup-#{user.id}-marketing-#{POLICY_VERSIONS.fetch('marketing')}"
      )
    end

    def current_for(user, policy_key)
      where(user: user, policy_key: policy_key).order(created_at: :desc, id: :desc).first
    end

    def granted?(user, policy_key)
      record = current_for(user, policy_key)
      record.present? && !record.action_withdrawn?
    end

    # True when the user has accepted the currently published version of
    # both required policies.
    def accepted_current_versions?(user)
      REQUIRED_POLICY_KEYS.all? do |policy_key|
        record = current_for(user, policy_key)
        record.present? && record.action_accepted? && record.policy_version == POLICY_VERSIONS.fetch(policy_key)
      end
    end

    def pending_reacceptance?(user)
      !accepted_current_versions?(user)
    end
  end
end
