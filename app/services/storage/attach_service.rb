# frozen_string_literal: true

# Storage::AttachService — Atomic purpose: the single write path for owner-slot
# attachments (avatars, entity images, document/ticket files, comment files).
#
# Why it exists: every attachment must become a StoredFile in its hidden
# `system/<table>/<slot>` folder with the same metadata, validation, and
# cleanup rules as the folder browser. Only the folder-browser upload
# (Companies::StoredFilesController#create) and the import CSV source file
# (Imports::FileIngestService) attach blobs directly.
# How it works:
#   1. Resolve the owner's company (company-less owners raise RecordInvalid)
#      and the hidden system folder leaf.
#   2. Build every candidate StoredFile in the owner's slot association without
#      saving anything (capturing any previous has_one record first).
#   3. Validate every candidate, then the owner (owner-level count/size/type
#      validations see the candidates through the association target). Any
#      failure raises ActiveRecord::RecordInvalid and persists nothing.
#   4. Save all candidates in one transaction. Active Storage uploads run in
#      after_commit; when this service owns the transaction, an upload failure
#      is caught here, the missing-object record(s) are discarded and the
#      failure is raised as RecordInvalid ("File upload failed. Please try
#      again."). When nested in a caller's transaction the upload defers to
#      that outer commit, so the caller wraps the transaction in
#      `with_upload_guard(records)`.
#   5. For replace: true (has_one slots), destroy the captured previous record
#      only after the transaction commits.
# Docs: docs/STORAGE.md
module Storage
  class AttachService
    UPLOAD_FAILED_MESSAGE = "upload failed. Please try again."

    # Runs the block (a transaction that may attach records into `records`).
    # A storage upload raised at commit leaves the rows committed without their
    # object; discard each missing-object record and raise the standard
    # RecordInvalid. Non-upload errors propagate untouched.
    def self.with_upload_guard(records)
      yield
    rescue ActiveRecord::RecordInvalid
      raise
    rescue StandardError
      failed = discard_missing_uploads!(records)
      if failed
        failed.errors.add(:file, UPLOAD_FAILED_MESSAGE)
        raise ActiveRecord::RecordInvalid.new(failed)
      end
      raise
    end

    # Discards every persisted record in `records` whose storage object never
    # landed and returns the first failed record (nil when all are present or
    # the transaction rolled back).
    def self.discard_missing_uploads!(records)
      failed = Array(records).select(&:persisted?).select { |record| missing_from_storage?(record) }
      failed.each(&:discard_failed_upload!)
      failed.first
    end

    def self.missing_from_storage?(record)
      blob = record.file.blob if record.file.attached?
      return true if blob.nil?

      !blob.service.exist?(blob.key)
    rescue StandardError
      true
    end
    private_class_method :missing_from_storage?

    # attachment_name: slot name (also the association name on the owner).
    # files: array of Rack/ActionDispatch uploaded files OR hashes
    #        { io:, filename:, content_type: }.
    # Returns the persisted StoredFile records.
    # Raises ActiveRecord::RecordInvalid (owner or candidate errors) on failure.
    def self.call(owner:, attachment_name:, files:, replace: false)
      new(owner: owner, attachment_name: attachment_name, files: files, replace: replace).call
    end

    def initialize(owner:, attachment_name:, files:, replace:)
      @owner = owner
      @attachment_name = attachment_name.to_s
      @slot = @attachment_name.to_sym
      @files = Array(files).compact_blank
      @replace = replace
    end

    def call
      @reflection = @owner.class.reflect_on_association(@slot)
      raise ArgumentError, "#{@owner.class} has no #{@slot} StoredFile slot" if @reflection.nil?
      return [] if @files.empty?

      @company = SystemFolderService.company_for(@owner)
      raise_company_missing! if @company.nil?
      raise ArgumentError, "#{@owner.class}##{@slot} owner must be persisted before attaching" unless @owner.persisted?

      reject_occupied_has_one!
      folder = SystemFolderService.ensure!(company: @company, owner: @owner, attachment_name: @attachment_name)
      previous = capture_previous

      candidates = @files.map { |file| build_candidate(folder, file) }
      candidates.each do |candidate|
        raise ActiveRecord::RecordInvalid.new(candidate) unless candidate.valid?
      end
      validate_owner_with(candidates)

      save_all(candidates)
      @owner.association(@slot).reset
      destroy_previous(previous)
      @owner.association(@slot).reset
      candidates
    end

    private

    def raise_company_missing!
      @owner.errors.add(:company, "is required to attach files")
      raise ActiveRecord::RecordInvalid.new(@owner)
    end

    def has_one?
      @reflection.macro == :has_one
    end

    # has_one slots hold one file; callers wanting to swap an avatar pass
    # replace: true. Anything else must be rejected before building so no row
    # lands unnoticed.
    def reject_occupied_has_one!
      return unless has_one? && !@replace

      existing = @owner.public_send(@slot)
      return unless existing.present? && existing.persisted?

      existing.errors.add(@slot, "can only have one file")
      raise ActiveRecord::RecordInvalid.new(existing)
    end

    def capture_previous
      return [] unless has_one? && @replace

      Array(@owner.public_send(@slot)).compact.select(&:persisted?)
    end

    def build_candidate(folder, file)
      candidate = StoredFile.new(
        company: @company,
        folder: folder,
        attachable: @owner,
        attachment_name: @attachment_name,
        name: uploaded_filename(file)
      )
      attach_file(candidate, file)
      candidate
    end

    # Runs the owner's own slot validations (count/size/type rules) against the
    # unsaved candidates WITHOUT assigning them through the association writer:
    # Rails' has_one writer destroys the existing target immediately when
    # replaced, which would lose the old avatar even when validation fails.
    def validate_owner_with(candidates)
      association = @owner.association(@slot)
      was_loaded = association.loaded?
      original = was_loaded ? association.target : nil
      begin
        if has_one?
          association.target = candidates.first
        else
          existing = was_loaded ? Array(original) : @owner.public_send(@slot).to_a
          association.target = existing + candidates
        end
        raise ActiveRecord::RecordInvalid.new(@owner) unless @owner.valid?
      ensure
        if was_loaded
          association.target = original || (has_one? ? nil : [])
        else
          association.reset
        end
      end
    end

    def uploaded_filename(file)
      filename = if file.is_a?(Hash)
        file[:filename] || file["filename"]
      elsif file.respond_to?(:original_filename)
        file.original_filename
      elsif file.respond_to?(:path)
        File.basename(file.path)
      end
      filename.to_s[0, 255]
    end

    def attach_file(candidate, file)
      if file.is_a?(Hash)
        candidate.file.attach(
          io: file[:io] || file["io"],
          filename: file[:filename] || file["filename"],
          content_type: file[:content_type] || file["content_type"]
        )
      else
        candidate.file.attach(file)
      end
    end

    def save_all(candidates)
      saved = []
      self.class.with_upload_guard(saved) do
        ActiveRecord::Base.transaction do
          candidates.each do |candidate|
            candidate.save!
            saved << candidate
          end
        end
      end
      saved
    end

    # Replace semantics: the old record dies only after the new one committed.
    def destroy_previous(previous)
      return if previous.blank?

      previous.each do |record|
        next unless record.persisted?

        record.destroy!
      end
    end
  end
end
