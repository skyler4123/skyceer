# frozen_string_literal: true

# StoredFile — Atomic purpose: one uploaded file (Active Storage blob) owned by a
# company folder and optionally attached to a domain record.
#
# Why it exists: centralizes upload metadata, MIME/size validation, and import
# bookkeeping; the polymorphic attachable lets a file belong to an import or
# another record without a per-domain table.
# How it works: has_one_attached :file with :thumb (STORAGE_THUMB_DIMENSIONS) and
# :preview (STORAGE_PREVIEW_DIMENSIONS) variants used by the folder browser
# previews; variants are uploaded beside the original and purged with the blob on
# delete (dependent: :purge_later). before_save syncs file_size, content_type,
# extension, and name from the blob. Validations enforce the same company for
# folder/attachable plus the ACCEPTABLE_STORED_FILE_TYPES and
# STORED_FILE_MAX_SIZES_BY_TYPE limits, and the per-company storage quota
# (STORAGE_QUOTA_LIMIT_BYTES on create — see #within_storage_quota).
# Import row counts live in metadata via
# store_accessor (see docs/STORAGE.md, docs/IMPORT.md).
# Main associations: belongs_to :company (touch), :folder, :attachable
# (polymorphic, optional); has_one_attached :file (+:thumb, :preview variants).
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
    attachable.variant :thumb, resize_to_limit: STORAGE_THUMB_DIMENSIONS
    attachable.variant :preview, resize_to_limit: STORAGE_PREVIEW_DIMENSIONS
  end

  # --- Validations ---
  validates :name, presence: true, length: { maximum: 255 }
  validates :folder, presence: true
  validate :folder_same_company
  validate :attachable_same_company
  validate :file_must_be_attached
  validate :acceptable_file
  validate :within_storage_quota, on: :create

  # --- Callbacks ---
  before_save :sync_file_metadata

  def download_url
    return nil unless file.attached?

    Rails.application.routes.url_helpers.rails_blob_path(file, only_path: true, disposition: "attachment")
  end

  # True when the upload is an image the browser can preview. Uses the same
  # MIME→category map as validation and statistics (one source of truth).
  def image?
    file.attached? && self.class.file_category(content_type) == :image
  end

  # Paths to the variants, or nil when the file is not an image or the variant
  # cannot be described. Intentionally not `.processed`: the JSON response must
  # never block on ImageMagick; Active Storage processes the variant lazily on
  # the first representation request and caches it.
  def thumb_url
    representation_url(:thumb)
  end

  def preview_url
    representation_url(:preview)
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

  def representation_url(name)
    return nil unless image?

    Rails.application.routes.url_helpers.rails_representation_url(file.variant(name), only_path: true)
  rescue StandardError
    nil
  end

  def folder_same_company
    return if folder.blank? || company_id.blank?

    errors.add(:folder, "must belong to the same company") unless folder.company_id == company_id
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

  # Hard per-company cap (STORAGE_QUOTA_LIMIT_BYTES, 1 GB = 1024 MB) on the
  # SUM(file_size) meter — the same total Storage::CounterService bills
  # from. Create-only: renames/metadata updates of existing files are
  # never blocked, and deletes always free quota. Incoming size is the
  # blob's byte_size (file_size syncs only in before_save, after
  # validation). STORAGE_QUOTA_ENABLED is read here, at validation time,
  # so specs can stub_const it.
  def within_storage_quota
    return unless STORAGE_QUOTA_ENABLED
    return if company.blank? || !file.attached? || file.blob.blank?

    projected = company.stored_files.sum(:file_size).to_i + file.blob.byte_size
    return if projected <= STORAGE_QUOTA_LIMIT_BYTES

    errors.add(:file, "would exceed the company storage limit of " \
                       "#{STORAGE_QUOTA_LIMIT_BYTES / 1.megabyte} MB — " \
                       "delete some files to free space")
  end

  def max_size_for(content_type)
    STORED_FILE_MAX_SIZES_BY_TYPE[self.class.file_category(content_type)]
  end

  def sync_file_metadata
    return unless file.attached? && file.blob.present?

    self.file_size = file.blob.byte_size
    self.content_type = file.blob.content_type
    self.extension = file.blob.filename.extension_without_delimiter.downcase
    self.name = file.blob.filename.to_s if name.blank?
  end
end
