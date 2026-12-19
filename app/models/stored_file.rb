# frozen_string_literal: true

# StoredFile — Atomic purpose: one uploaded file (Active Storage blob) owned by a
# company folder and optionally attached to a domain record.
#
# Why it exists: centralizes upload metadata, MIME/size validation, and import
# bookkeeping; the polymorphic attachable lets a file belong to an import or
# another record without a per-domain table.
# How it works: one named has_one_attached per declared storage provider
# (:local_attachment, :amazon_attachment, :test_attachment; google/microsoft
# get their declaration + service gem + storage.yml entry together when
# activated), each with the browser variants
# (:thumb, :preview) plus the shared slot variants (:mini, :medium,
# :profile, :display, :card, :full); variants are uploaded beside the
# original and purged with the blob on delete (dependent: :purge_later).
# #file is a proxy returning the current default provider's attachment, then
# the fallback provider's, then any attached provider's — so every existing
# .file caller keeps working while copies replicate between providers (see
# STORED_FILE_PROVIDER_CONFIG and docs/STORAGE.md). attachment_name discriminates owner slots
# ("avatar", "images", "files", "image", "file"); it is required when attachable
# is present and nil for plain folder-browser uploads. before_save syncs
# file_size, content_type, extension, and name from the blob. Validations
# enforce the same company for folder/attachable plus the
# ACCEPTABLE_STORED_FILE_TYPES and STORED_FILE_MAX_SIZES_BY_TYPE limits. Import
# row counts live in metadata via store_accessor (see docs/STORAGE.md,
# docs/IMPORT.md).
# Main associations: belongs_to :company (touch), :folder, :attachable
# (polymorphic, optional); per-provider has_one_attached attachments
# (+:thumb, :preview, :mini, :medium, :profile, :display, :card, :full
# variants on each), read through the #file proxy.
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

  # One attachment per storage provider, declared explicitly (no
  # metaprogramming): STORED_FILE_ATTACHMENTS_BY_PROVIDER maps provider ->
  # attachment for runtime dispatch, but the macros stay written out so a
  # provider cannot appear/disappear by configuration alone. Variants are
  # repeated on each attachment so whichever copy #file resolves to can
  # render them (generated lazily in that provider's service).
  has_one_attached :local_attachment, service: :local, dependent: :purge_later do |attachable|
    attachable.variant :mini, resize_to_limit: STORAGE_MINI_DIMENSIONS
    attachable.variant :medium, resize_to_limit: AVATAR_MEDIUM_DIMENSIONS
    attachable.variant :profile, resize_to_limit: AVATAR_PROFILE_DIMENSIONS
    attachable.variant :display, resize_to_limit: STORAGE_DISPLAY_DIMENSIONS
    attachable.variant :card, resize_to_fill: AVATAR_CARD_DIMENSIONS
    attachable.variant :full, resize_to_limit: AVATAR_FULL_DIMENSIONS
    attachable.variant :thumb, resize_to_limit: STORAGE_THUMB_DIMENSIONS
    attachable.variant :preview, resize_to_limit: STORAGE_PREVIEW_DIMENSIONS
  end

  has_one_attached :amazon_attachment, service: :amazon, dependent: :purge_later do |attachable|
    attachable.variant :mini, resize_to_limit: STORAGE_MINI_DIMENSIONS
    attachable.variant :medium, resize_to_limit: AVATAR_MEDIUM_DIMENSIONS
    attachable.variant :profile, resize_to_limit: AVATAR_PROFILE_DIMENSIONS
    attachable.variant :display, resize_to_limit: STORAGE_DISPLAY_DIMENSIONS
    attachable.variant :card, resize_to_fill: AVATAR_CARD_DIMENSIONS
    attachable.variant :full, resize_to_limit: AVATAR_FULL_DIMENSIONS
    attachable.variant :thumb, resize_to_limit: STORAGE_THUMB_DIMENSIONS
    attachable.variant :preview, resize_to_limit: STORAGE_PREVIEW_DIMENSIONS
  end

  # Test-only Disk service (config/storage.yml `test:`): declared so specs
  # write through the same #file proxy as production. Never active outside
  # the test environment's provider config.
  has_one_attached :test_attachment, service: :test, dependent: :purge_later do |attachable|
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
  after_commit :enqueue_replica_job, on: :create, if: -> { STORED_FILE_ACTIVE_PROVIDERS.size > 1 }

  # The canonical attachment proxy: the current default provider's copy if
  # attached, else the fallback provider's, else any attached copy in
  # preference order. Returns the (unattached) default proxy when nothing is
  # attached so `candidate.file.attach(...)` on a new record writes to the
  # default provider. Every pre-existing .file caller keeps working.
  def file
    self.class.provider_preference_order.each do |provider|
      attachment = public_send(self.class.attachment_name_for(provider))
      return attachment if attachment.attached?
    end
    public_send(self.class.attachment_name_for(self.class.default_provider))
  end

  # Writer matching the old has_one_attached :file setter (constructor
  # `file:` attribute / `record.file = io`): always writes to the current
  # default provider's attachment, mirroring the #file getter's fallback.
  def file=(attachable)
    public_send("#{self.class.attachment_name_for(self.class.default_provider)}=", attachable)
  end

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

  # The provider new uploads are written to (config.active_storage.service).
  def self.default_provider
    Rails.application.config.active_storage.service.to_sym
  end

  # Provider -> attachment name (STORED_FILE_ATTACHMENTS_BY_PROVIDER).
  def self.attachment_name_for(provider)
    STORED_FILE_ATTACHMENTS_BY_PROVIDER.fetch(provider.to_sym)
  end

  # Provider -> ActiveStorage association name for queries (where.missing,
  # includes): has_one_attached :x defines the :x_attachment association
  # behind the :x proxy, e.g. :local_attachment_attachment.
  def self.attachment_association_name_for(provider)
    :"#{attachment_name_for(provider)}_attachment"
  end

  # Read/source preference: default first, then the fallback provider (when
  # set), then the remaining active providers, then any other declared
  # provider — de-duplicated, nils removed.
  def self.provider_preference_order
    [ default_provider, STORED_FILE_FALLBACK_PROVIDER,
      *STORED_FILE_ACTIVE_PROVIDERS, *STORED_FILE_ATTACHMENTS_BY_PROVIDER.keys ].compact.uniq
  end

  # Records missing a named attachment for at least one active provider.
  # Attachment presence only (no object-level exist? check) — the replica
  # job verifies reachability per provider before skipping. Empty in
  # single-provider mode, where backfill is meaningless.
  def self.missing_replicas
    return none if STORED_FILE_ACTIVE_PROVIDERS.size < 2

    # IN-subqueries per provider, OR-combined: where.missing scopes carry
    # different LEFT JOINs, which Relation#or rejects as incompatible.
    scopes = STORED_FILE_ACTIVE_PROVIDERS.map do |provider|
      where(id: where.missing(attachment_association_name_for(provider)).select(:id))
    end
    scopes.reduce { |combined, scope| combined.or(scope) } || none
  end

  # How many records have no copy on the given provider — the deploy gate
  # for a provider switch (must reach 0 before the old provider is purged).
  def self.missing_replica_count(provider)
    where.missing(attachment_association_name_for(provider)).count
  end

  # Sync progress for one provider, computed on demand from attachment
  # presence (no stored counters): counts, percent copied, the pace budget,
  # and minutes remaining at that pace. Attachment presence only — the
  # replica job additionally verifies each object is reachable.
  def self.replication_status(provider)
    provider = provider.to_sym
    missing = missing_replica_count(provider)
    total = count
    copied = total - missing
    rate = STORAGE_REPLICATION_RECORDS_PER_MINUTE
    {
      provider: provider,
      total_files: total,
      copied_files: copied,
      missing_files: missing,
      percent_copied: total.zero? ? 100.0 : (copied * 100.0 / total).round(2),
      records_per_minute: rate,
      estimated_minutes_remaining: rate.to_i.positive? ? (missing.to_f / rate).ceil : nil
    }
  end

  # Enqueues the backfill batch job and returns immediately. This is the
  # BootTask-safe entry point: the boot winner only enqueues, the copying
  # happens in Storage::ReplicaJob workers. See docs/STORAGE.md runbook.
  def self.enqueue_missing_replicas
    Storage::ReplicaBackfillJob.set(priority: JOB_PRIORITIES.fetch(:background)).perform_later
  end

  # Synchronous backfill for console/rake/emergency use. Prefer
  # enqueue_missing_replicas anywhere boot or request time is involved.
  def self.backfill_missing_replicas
    missing_replicas.find_each do |record|
      record.replicate_missing_providers!
    end
  end

  # Removes every copy held on a retired provider (attachment destroyed,
  # blob purged via Active Storage's purge queue); StoredFile rows and
  # copies on other providers are untouched. Refuses the default provider,
  # the fallback provider, any provider still in the active list, and
  # undeclared providers — retire in order: remove from the active list
  # (deploy), clear fallback, then purge. Returns the number purged.
  def self.purge_provider(provider)
    provider = provider.to_sym
    raise ArgumentError, "unknown provider: #{provider}" unless STORED_FILE_ATTACHMENTS_BY_PROVIDER.key?(provider)
    raise ArgumentError, "cannot purge the default provider (#{provider})" if provider == default_provider
    raise ArgumentError, "cannot purge the fallback provider (#{provider})" if provider == STORED_FILE_FALLBACK_PROVIDER
    if STORED_FILE_ACTIVE_PROVIDERS.include?(provider)
      raise ArgumentError, "cannot purge a provider still in the active list (#{provider})"
    end

    attachment_name = attachment_name_for(provider)
    purged = 0
    find_each do |record|
      attachment = record.public_send(attachment_name)
      next unless attachment.attached?

      attachment.purge_later
      purged += 1
    end
    purged
  end

  # This record's copy state across the active providers (attachment
  # presence; see replication_complete?).
  def replication_status
    present = STORED_FILE_ACTIVE_PROVIDERS.select do |provider|
      public_send(self.class.attachment_name_for(provider)).attached?
    end
    { present_providers: present, missing_providers: STORED_FILE_ACTIVE_PROVIDERS - present }
  end

  # True when every active provider holds a copy of this file.
  def replication_complete?
    replication_status[:missing_providers].empty?
  end

  # Copies this file to every active provider that does not already hold a
  # reachable copy (see STORED_FILE_PROVIDER_CONFIG). Returns the providers
  # copied/repaired this run. Every missing provider is attempted; the first
  # failure is raised after the rest ran, so a retry only redoes what failed.
  # Logs ids/provider only — filenames can be personal data.
  def replicate_missing_providers!
    return [] if STORED_FILE_ACTIVE_PROVIDERS.size < 2

    missing = STORED_FILE_ACTIVE_PROVIDERS.reject { |provider| provider_copy_present?(provider) }
    return [] if missing.empty?

    source_blob = replication_source_blob
    raise "no readable source copy for StoredFile #{id}" if source_blob.nil?

    copied = []
    first_error = nil
    missing.each do |provider|
      begin
        copy_to_provider(provider, source_blob)
        copied << provider
      rescue StandardError => e
        first_error ||= e
        Rails.logger.warn("[StoredFile] Replica copy failed for #{id} to #{provider}: #{e.class}: #{e.message}")
      end
    end
    raise first_error if first_error

    copied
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

  def enqueue_replica_job
    Storage::ReplicaJob.set(priority: JOB_PRIORITIES.fetch(:background)).perform_later(id)
  end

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

  # True when the provider's attachment exists and its object is reachable
  # in that provider's service.
  def provider_copy_present?(provider)
    attachment = public_send(self.class.attachment_name_for(provider))
    return false unless attachment.attached?

    blob = attachment.blob
    blob.service.exist?(blob.key)
  rescue StandardError
    false
  end

  # First preference-ordered attached copy whose object is reachable.
  def replication_source_blob
    self.class.provider_preference_order.each do |provider|
      attachment = public_send(self.class.attachment_name_for(provider))
      next unless attachment.attached?

      blob = attachment.blob
      begin
        return blob if blob.service.exist?(blob.key)
      rescue StandardError
        next
      end
    end
    nil
  end

  # Streams the source blob (Tempfile via Blob#open, never whole-file in
  # memory) to the target provider. When the target attachment already
  # exists its object can only be missing (checked by the caller), so the
  # bytes are re-uploaded under the same blob/key; otherwise a new blob is
  # created on the target service, uploaded, then attached — an upload
  # failure therefore never leaves a dangling attachment pointing at a
  # missing object (at worst an unattached blob row/object).
  def copy_to_provider(provider, source_blob)
    attachment = public_send(self.class.attachment_name_for(provider))
    source_blob.open do |file|
      if attachment.attached?
        blob = attachment.blob
        blob.service.upload(blob.key, file, checksum: blob.checksum)
      else
        blob = ActiveStorage::Blob.create_and_upload!(
          io: file,
          filename: source_blob.filename,
          content_type: source_blob.content_type,
          metadata: source_blob.metadata,
          service_name: provider.to_s
        )
        attachment.attach(blob)
      end
    end
  end

  def sync_file_metadata
    return unless file.attached? && file.blob.present?

    self.file_size = file.blob.byte_size
    self.content_type = file.blob.content_type
    self.extension = file.blob.filename.extension_without_delimiter.downcase
    self.name = file.blob.filename.to_s if name.blank?
  end
end
