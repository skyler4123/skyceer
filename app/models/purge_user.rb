# frozen_string_literal: true

# PurgeUser — Atomic purpose: one scheduled hard-delete of a User account after a 30-day undo window.
#
# Why it exists: immediate account erasure is irreversible; a mistaken or misused
# deletion request needs a recovery window before the credential layer is really
# destroyed. The row is the schedule: created when the user confirms deletion,
# cancelled if they restore in time, and worked by a daily sweeper afterwards.
# How it works: `grace_period_days` is snapshotted from ACCOUNT_DELETION_GRACE_DAYS
# at scheduling and `purge_at` is derived from it (never hard-coded downstream);
# while a row is active the user is locked out of sign-in; the purge job runs the
# erase steps in Users::AccountErasureService and completes the row in the same
# transaction. To extend this pattern to another resource: create its own
# Purge<Resource> table/model + sweeper + worker with this same status/attempt/
# claim contract and its own tombstone effects and purge steps — see the
# "Delayed purge (PurgeX)" recipe in docs/PERSONAL_DATA_PROTECTION.md.
# Main associations: belongs_to :user (optional — no FK, the completed row
# survives the user's destroy as an opaque tombstone), belongs_to :company (optional).
class PurgeUser < ApplicationRecord
  # --- Attributes ---
  attribute :permission_resource_name, :string, default: "PurgeUser"
  attribute :grace_period_days, :integer, default: -> { ACCOUNT_DELETION_GRACE_DAYS }

  # --- Enums ---
  enum :lifecycle_status, LIFECYCLE_STATUS, prefix: true
  enum :status, PURGE_USER_STATUSES, prefix: true, default: :pending

  generates_token_for :account_restore, expires_in: ACCOUNT_DELETION_GRACE_DAYS.days do
    [ purge_at.to_i ]
  end

  # --- Associations ---
  belongs_to :user, optional: true
  belongs_to :company, optional: true

  # --- Scopes ---
  scope :active, -> { where(status: [ PURGE_USER_STATUSES[:pending], PURGE_USER_STATUSES[:processing] ]) }
  scope :due, -> {
    where(status: PURGE_USER_STATUSES[:pending])
      .where(purge_at: ..Time.current)
      .and(where(next_attempt_at: nil).or(where(next_attempt_at: ..Time.current)))
  }

  # --- Validations ---
  validates :grace_period_days, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :purge_at, presence: true
  validate :single_active_purge_per_user

  # --- Callbacks ---
  before_validation :derive_schedule, on: :create

  def restorable?
    status_pending? && purge_at.future?
  end

  private
    def derive_schedule
      self.requested_at ||= Time.current
      self.purge_at ||= requested_at + grace_period_days.to_i.days
    end

    def single_active_purge_per_user
      return unless status_pending? || status_processing?

      conflict = self.class.active.where(user_id: user_id).where.not(id: id)
      errors.add(:user, "already has a scheduled purge") if conflict.exists?
    end
end
