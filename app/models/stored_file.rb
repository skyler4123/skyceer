# frozen_string_literal: true

# StoredFile — Atomic purpose: one uploaded file (Active Storage blob) owned by a
# company folder and optionally attached to a domain record.
#
# Why it exists: centralizes upload metadata, MIME/size validation, and import
# bookkeeping; the polymorphic attachable lets a file belong to an import or
# another record without a per-domain table.
# How it works: has_one_attached :file with browser variants (:thumb, :preview)
# plus the shared slot variants (:mini, :medium, :profile, :display, :card,
# :full); variants are uploaded beside the original and purged with the blob on
# delete (dependent: :purge_later). During a storage migration campaign an
# after_commit hook registers a StorageReplica so new files dual-write to the
# target service, and a before_destroy hook enqueues deletion of the extra
# copies (docs/STORAGE.md §10). attachment_name discriminates owner slots
# ("avatar", "images", "files", "image", "file"); it is required when attachable
# is present and nil for plain folder-browser uploads. before_save syncs
# file_size, content_type, extension, and name from the blob. Validations
# enforce the same company for folder/attachable plus the
# ACCEPTABLE_STORED_FILE_TYPES and STORED_FILE_MAX_SIZES_BY_TYPE limits. Import
# row counts live in metadata via store_accessor (see docs/STORAGE.md,
# docs/IMPORT.md).
# Main associations: belongs_to :company (touch), :folder, :attachable
# (polymorphic, optional); has_one_attached :file (+:thumb, :preview, :mini,
# :medium, :profile, :display, :card, :full variants).
class StoredFile < ApplicationRecord
  attribute :permission_resource_name, :string, default: -> { self.name }
  store_accessor :metadata, :row_count

  # --- Enums ---
  enum :lifecycle_status, LIFECYCLE_STATUS, prefix: true
  enum :workflow_status, WORKFLOW_STATUS, prefix: true
  enum :business_type, { general: 0 }, prefix: true

  # --- Associations ---
  belongs_to :company, touch: true
  belongs_to :folder
  belongs_to :attachable, polymorphic: true, optional: true
  belongs_to :parent_stored_file, class_name: "StoredFile", optional: true
  has_many :versions, class_name: "StoredFile", foreign_key: :parent_stored_file_id, dependent: :nullify, inverse_of: :parent_stored_file
  has_many :signature_requests, dependent: :destroy

  has_one_attached :file, dependent: :purge_later do |attachable|
    attachable.variant :mini, resize_to_limit: STORAGE_MINI_DIMENSIONS
    attachable.variant :medium, resize_to_limit: AVATAR_MEDIUM_DIMENSIONS
    attachable.variant :profile, resize_to_limit: AVATAR_PROFILE_DIMENSIONS
    attachable.variant :display, resize_to_limit: STORAGE_DISPLAY_DIMENSIONS
    attachable.variant :card, resize_to_fill: AVATAR_CARD_DIMENSIONS
    attachable.variant :full, resize_to_limit: AVATAR_FULL_DIMENSIONS
    attachable.variant :thumb, resize_to_limit: STORAGE_THUMB_DIMENSIONS
    attachable.variant :preview, resize_to_limit: STORAGE_PREVIEW_DIMENSIONS
  end

  # --- Validations ---
  validates :name, presence: true, length: { maximum: 255 }
  validates :attachment_name, presence: true, if: :attachable_id
  validates :folder, presence: true
  validate :attachable_name_pairing
  validate :folder_same_company
  validate :attachable_same_company
  validate :file_must_be_attached
  validate :acceptable_file

  # --- Callbacks ---
  before_save :sync_file_metadata
  after_commit :enqueue_storage_replica, on: :create
  before_destroy :enqueue_storage_replica_cleanups

  def download_url(disposition: "attachment")
    return nil unless file.attached?

    Rails.application.routes.url_helpers.rails_blob_path(file, only_path: true, disposition: disposition)
  end

  # True when the upload is an image the browser can preview. Uses the same
  # MIME→category map as validation and statistics (one source of truth).
  def image?
    file.attached? && self.class.file_category(effective_content_type) == :image
  end

  # Paths to the variants, or nil when the file is not an image or the variant
  # cannot be described. Intentionally not `.processed`: the JSON response must
  # never block on ImageMagick; Active Storage processes the variant lazily on
  # the first representation request and caches it.
  def variant_url(name)
    return nil unless image?

    Rails.application.routes.url_helpers.rails_representation_url(file.variant(name), only_path: true)
  rescue StandardError
    nil
  end

  def display_url
    variant_url(:display)
  end

  def thumb_url
    variant_url(:thumb)
  end

  def preview_url
    variant_url(:preview)
  end

  # Owner validations run before save syncs the audit columns from the blob.
  def effective_content_type
    file.attached? ? file.blob.content_type : content_type
  end

  def effective_byte_size
    file.attached? ? file.blob.byte_size : file_size
  end

  # Removes this record after a failed storage upload. ActiveStorage uploads
  # in an after_commit callback, so the StoredFile/blob/attachment rows are
  # already committed when the storage service call raises — without this a
  # phantom file with no object in storage stays listed in the folder. The
  # blob is purged through dependent: :purge_later. Best-effort: a cleanup
  # failure (e.g. the DB is the thing that died) must not mask the original
  # upload error, so it is logged and swallowed.
  def discard_failed_upload!
    return unless persisted?

    destroy!
  rescue StandardError => e
    Rails.logger.warn("[StoredFile] Failed to discard failed upload #{id}: #{e.class}: #{e.message}")
    nil
  end

  # Coarse upload category for a MIME type. Single source of truth for both
  # #max_size_for and Storage::StatisticsService (stats buckets).
  def self.file_category(content_type)
    ct = content_type.to_s
    return :image if ct.start_with?("image/")
    return :pdf if ct == "application/pdf"
    return :text if %w[text/plain text/csv].include?(ct)
    return :archive if %w[
      application/zip application/x-zip-compressed
      application/x-rar-compressed application/vnd.rar
    ].include?(ct)

    :office
  end

  private

  def folder_same_company
    return if folder.blank? || company_id.blank?

    errors.add(:folder, "must belong to the same company") unless folder.company_id == company_id
  end

  def attachable_name_pairing
    return if attachment_name.blank?

    errors.add(:attachable_id, :blank) if attachable.blank?
  end

  def attachable_same_company
    return if attachable.blank? || company_id.blank?
    return unless attachable.respond_to?(:company_id)

    errors.add(:attachable, "must belong to the same company") unless attachable.company_id == company_id
  end

  def file_must_be_attached
    errors.add(:file, "must be attached") unless file.attached?
  end

  def acceptable_file
    return unless file.attached? && file.blob.present?

    content_type = file.blob.content_type
    unless ACCEPTABLE_STORED_FILE_TYPES.include?(content_type)
      errors.add(:file, "type #{content_type} is not allowed")
      return
    end

    limit = max_size_for(content_type)
    return if limit.blank?

    if file.blob.byte_size > limit
      errors.add(:file, "is too big (max #{limit / 1.megabyte}MB for this file type)")
    end
  end

  def max_size_for(content_type)
    STORED_FILE_MAX_SIZES_BY_TYPE[self.class.file_category(content_type)]
  end

  # Dual-write during a storage migration campaign (docs/STORAGE.md §10):
  # register this file's replica and enqueue its copy to the target service.
  # No-op unless a sync-active campaign exists, so the normal single-provider
  # path pays one indexed lookup per upload and nothing else.
  def enqueue_storage_replica
    return unless file.attached?

    campaign = StorageCampaign.sync_active_campaign
    return if campaign.blank? || !campaign.sync_enabled_for_target?

    Storage::ReplicaRegistrarService.call(campaign: campaign, stored_file: self)
  end

  # Erasure must reach every copy: during a campaign (and the post-promotion
  # soak, while the old copy still exists) enqueue deletion of the target
  # copy — and the source copy when this file was already promoted — with
  # captured key/provider args that survive this row's destruction. The
  # normal dependent: :purge_later still removes the serving copy.
  def enqueue_storage_replica_cleanups
    return if StorageCampaign.active.blank?

    StorageReplica.where(stored_file_id: id).where.not(status: :cleaned).find_each do |replica|
      campaign = replica.campaign
      next unless campaign.active?

      replica.mark_obsolete! unless replica.status_obsolete?
      enqueue_replica_cleanup(campaign, replica, campaign.target_service)
      if replica.promoted_at.present?
        enqueue_replica_cleanup(campaign, replica, campaign.source_service)
      end
    end
  end

  def enqueue_replica_cleanup(campaign, replica, provider)
    StorageReplicas::CleanupJob.perform_later(
      campaign_id: campaign.id, replica_id: replica.id,
      provider: provider, key: replica.blob_key
    )
  end

  def sync_file_metadata
    return unless file.attached? && file.blob.present?

    self.file_size = file.blob.byte_size
    self.content_type = file.blob.content_type
    self.extension = file.blob.filename.extension_without_delimiter.downcase
    self.name = file.blob.filename.to_s if name.blank?
  end
end
