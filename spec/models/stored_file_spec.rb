# frozen_string_literal: true

require "rails_helper"

RSpec.describe StoredFile, type: :model do
  let!(:company) { create(:company) }
  let!(:folder) { Folder.create!(company: company, name: "Bucket-A") }

  def pdf_attach(name = "doc.pdf")
    { io: Rails.root.join("faker/files/Untitled spreadsheet - Sheet1.pdf").open, filename: name, content_type: "application/pdf" }
  end

  def build_file(**attrs)
    StoredFile.new({ company: company, folder: folder, name: "contract.pdf" }.merge(attrs))
  end

  describe "success" do
    it "uploads a real faker pdf and syncs audit columns" do
      sf = build_file
      sf.file.attach(**pdf_attach)
      expect(sf.save).to be true
      sf.reload
      expect(sf.file).to be_attached
      expect(sf.file_size).to be > 0
      expect(sf.content_type).to eq("application/pdf")
      expect(sf.extension).to eq("pdf")
    end

    it "links to an invoice via attachable" do
      customer = create(:customer, company: company)
      order = create(:order, company: company, customer: customer)
      invoice = create(:invoice, order: order)
      sf = build_file(attachable: invoice, attachment_name: "invoice")
      sf.file.attach(**pdf_attach)
      expect(sf.save).to be true
      expect(sf.reload.attachable).to eq(invoice)
      expect(sf.attachment_name).to eq("invoice")
    end

    it "rejects an attachable without an attachment_name" do
      customer = create(:customer, company: company)
      order = create(:order, company: company, customer: customer)
      invoice = create(:invoice, order: order)
      sf = build_file(attachable: invoice)
      sf.file.attach(**pdf_attach)
      expect(sf).not_to be_valid
      expect(sf.errors[:attachment_name]).to be_present
    end

    it "rejects an attachment_name without an attachable" do
      sf = build_file(attachment_name: "avatar")
      sf.file.attach(**pdf_attach)
      expect(sf).not_to be_valid
      expect(sf.errors[:attachable_id]).to be_present
    end

    it "allows a plain folder-browser upload with neither attachable nor attachment_name" do
      sf = build_file
      sf.file.attach(**pdf_attach)
      expect(sf).to be_valid
    end
  end

  describe "failures" do
    it "rejects files at top level without folder" do
      sf = build_file(folder: nil)
      sf.file.attach(**pdf_attach)
      expect(sf).not_to be_valid
      expect(sf.errors[:folder].join).to match(/must exist|required|blank/i)
    end

    it "rejects cross-company folder" do
      other = create(:company)
      foreign_folder = Folder.create!(company: other, name: "Foreign")
      sf = build_file(folder: foreign_folder)
      sf.file.attach(**pdf_attach)
      expect(sf).not_to be_valid
    end

    it "rejects disallowed content type" do
      sf = build_file
      sf.file.attach(io: StringIO.new("#!/bin/sh"), filename: "run.sh", content_type: "application/x-sh")
      expect(sf).not_to be_valid
      expect(sf.errors.full_messages.join).to match(/type|allowed/i)
    end

    it "rejects oversize upload per CONSTANT" do
      sf = build_file
      big_limit = STORED_FILE_MAX_SIZES_BY_TYPE[:pdf]
      sf.file.attach(io: StringIO.new("a" * (big_limit + 1)), filename: "big.pdf", content_type: "application/pdf")
      expect(sf).not_to be_valid
      expect(sf.errors.full_messages.join).to match(/too big/i)
    end

    it "requires an attached file" do
      sf = build_file
      expect(sf).not_to be_valid
      expect(sf.errors[:file].join).to match(/attached|blank|required/i)
    end

    it "rejects cross-company attachable" do
      other = create(:company)
      other_customer = create(:customer, company: other)
      other_order = create(:order, company: other, customer: other_customer)
      foreign_invoice = create(:invoice, order: other_order)
      sf = build_file(attachable: foreign_invoice, attachment_name: "invoice")
      sf.file.attach(**pdf_attach)
      expect(sf).not_to be_valid
      expect(sf.errors.full_messages.join).to match(/company/i)
    end

    it "rejects spoofed extension with allowed MIME" do
      sf = build_file
      sf.file.attach(io: StringIO.new("#!/bin/sh"), filename: "run.sh", content_type: "text/plain")
      expect(sf).not_to be_valid
    end
  end

  describe "#discard_failed_upload!" do
    it "destroys a persisted record whose upload failed" do
      sf = build_file
      sf.file.attach(**pdf_attach)
      sf.save!
      expect { sf.discard_failed_upload! }.to change(described_class, :count).by(-1)
      expect(described_class.exists?(sf.id)).to be false
    end

    it "is a no-op for a record that was never persisted" do
      sf = build_file
      sf.file.attach(**pdf_attach)
      expect { sf.discard_failed_upload! }.not_to change(described_class, :count)
    end
  end

  describe ".file_category" do
    it "maps image content types to :image" do
      expect(described_class.file_category("image/png")).to eq(:image)
      expect(described_class.file_category("image/jpeg")).to eq(:image)
    end

    it "maps application/pdf to :pdf" do
      expect(described_class.file_category("application/pdf")).to eq(:pdf)
    end

    it "maps text/plain and text/csv to :text" do
      expect(described_class.file_category("text/plain")).to eq(:text)
      expect(described_class.file_category("text/csv")).to eq(:text)
    end

    it "maps zip/rar content types to :archive" do
      expect(described_class.file_category("application/zip")).to eq(:archive)
      expect(described_class.file_category("application/x-rar-compressed")).to eq(:archive)
    end

    it "maps office types, unknown, and nil content types to :office" do
      expect(described_class.file_category("application/msword")).to eq(:office)
      expect(described_class.file_category("application/octet-stream")).to eq(:office)
      expect(described_class.file_category(nil)).to eq(:office)
    end
  end

  describe "#image? and #thumb_url" do
    it "returns a representation URL for an image upload" do
      sf = attach_png(build_file(name: "photo.png"))
      sf.save!

      expect(sf.image?).to be true
      expect(sf.thumb_url).to include("/rails/active_storage/representations/")
    end

    it "returns nil for a non-image upload" do
      sf = build_file(name: "notes.txt")
      sf.file.attach(io: StringIO.new("hello"), filename: "notes.txt", content_type: "text/plain")
      sf.save!

      expect(sf.image?).to be false
      expect(sf.thumb_url).to be_nil
      expect(sf.preview_url).to be_nil
    end

    it "exposes a larger preview representation for an image upload" do
      sf = attach_png(build_file(name: "photo.png"))
      sf.save!

      expect(sf.preview_url).to include("/rails/active_storage/representations/")
      expect(sf.preview_url).not_to eq(sf.thumb_url)
    end

    it "serves every slot variant including mini, display, card, and full" do
      sf = attach_png(build_file(name: "photo.png"))
      sf.save!

      %i[mini medium profile display card full].each do |variant|
        expect(sf.variant_url(variant)).to include("/rails/active_storage/representations/")
      end
      expect(sf.display_url).to eq(sf.variant_url(:display))
      expect(sf.variant_url(:unknown_variant)).to be_nil
    end

    it "returns nil variant urls for a non-image" do
      sf = build_file(name: "notes.txt")
      sf.file.attach(io: StringIO.new("hello"), filename: "notes.txt", content_type: "text/plain")
      sf.save!

      expect(sf.variant_url(:display)).to be_nil
      expect(sf.display_url).to be_nil
    end

    it "allows choosing the download disposition" do
      sf = attach_png(build_file(name: "photo.png"))
      sf.save!

      expect(sf.download_url).to include("disposition=attachment")
      expect(sf.download_url(disposition: "inline")).to include("disposition=inline")
    end
  end

  describe "effective helpers" do
    it "reads content type and size from the attached blob before save syncs columns" do
      sf = build_file
      sf.file.attach(**pdf_attach)
      expect(sf.content_type).to be_nil
      expect(sf.effective_content_type).to eq("application/pdf")
      expect(sf.effective_byte_size).to be > 0
      expect(sf.effective_byte_size).to eq(sf.file.blob.byte_size)
    end

    it "falls back to the synced columns when no file is attached" do
      sf = build_file(content_type: "text/plain", file_size: 123)
      expect(sf.effective_content_type).to eq("text/plain")
      expect(sf.effective_byte_size).to eq(123)
    end
  end

  describe "#file proxy" do
    it "writes through the default provider attachment for an unsaved record" do
      sf = build_file
      sf.file.attach(**pdf_attach)
      expect(sf.test_attachment).to be_attached
      expect(sf.file.attached?).to be(true)
      expect(sf.file.blob.service_name).to eq("test")
    end

    it "accepts the file: constructor attribute, writing to the default provider" do
      sf = build_file(file: pdf_attach)
      expect(sf.save).to be(true)
      expect(sf.test_attachment).to be_attached
      expect(sf.file.blob.service_name).to eq("test")
    end

    it "reads from the only attached copy when the default copy is missing" do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      sf = build_file
      sf.local_attachment.attach(**pdf_attach)
      sf.save!
      expect(sf.file.blob.service_name).to eq("local")
      expect(sf.download_url).to include("/rails/active_storage/blobs/")
      local_blob = sf.local_attachment.blob
      sf.local_attachment.purge
      expect(local_blob.service.exist?(local_blob.key)).to be(false)
    end

    it "prefers the fallback provider over other attached copies" do
      allow(Rails.application.config.active_storage).to receive(:service).and_return(:amazon)
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[amazon local test])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", :local)
      sf = build_file
      sf.test_attachment.attach(**pdf_attach)
      sf.local_attachment.attach(**pdf_attach)
      sf.save!
      expect(sf.file.blob.service_name).to eq("local")
      local_blob = sf.local_attachment.blob
      sf.local_attachment.purge
      expect(local_blob.service.exist?(local_blob.key)).to be(false)
      sf.destroy!
    end

    it "orders providers default first, then fallback, then active, then declared" do
      allow(Rails.application.config.active_storage).to receive(:service).and_return(:amazon)
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[amazon local])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", :google)
      expect(described_class.provider_preference_order.first(3)).to eq(%i[amazon google local])
    end
  end

  describe "replica enqueue callback" do
    it "enqueues a replica job after create when more than one provider is active", :active_job do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      sf = build_file
      sf.file.attach(**pdf_attach)

      expect { sf.save! }.to have_enqueued_job(Storage::ReplicaJob).with(sf.id)
      enqueued = ActiveJob::Base.queue_adapter.enqueued_jobs.select { |job| job[:job] == Storage::ReplicaJob }
      expect(enqueued.map { |job| job[:priority] }).to eq([ JOB_PRIORITIES.fetch(:background) ])
    end

    it "enqueues nothing after create with a single active provider", :active_job do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      sf = build_file
      sf.file.attach(**pdf_attach)

      expect { sf.save! }.not_to have_enqueued_job(Storage::ReplicaJob)
    end
  end

  describe ".provider configuration" do
    it "includes the current default provider in the active list" do
      default = Rails.application.config.active_storage.service.to_sym
      expect(STORED_FILE_ACTIVE_PROVIDERS).to include(default)
    end

    it "pins the launch topology per environment" do
      expect(STORED_FILE_PROVIDER_CONFIG.fetch(:production)).to eq({ active: %i[local], fallback: nil })
      expect(STORED_FILE_PROVIDER_CONFIG.fetch(:development)).to eq({ active: %i[local amazon], fallback: :local })
      expect(STORED_FILE_PROVIDER_CONFIG.fetch(:test)).to eq({ active: %i[test], fallback: nil })
    end

    it "defaults the replication pace to 100 records per minute" do
      expect(STORAGE_REPLICATION_RECORDS_PER_MINUTE).to eq(100)
    end

    it "pins the project job priority tiers within 0 to 100, strictly increasing" do
      expect(JOB_PRIORITIES).to eq({ critical: 0, high: 25, normal: 50, low: 75, background: 100 })
      values = JOB_PRIORITIES.values
      expect(values).to all(be_between(0, 100))
      expect(values).to eq(values.sort.uniq)
    end

    it "keeps every env entry consistent: fallback nil or active, active providers declared and configured" do
      configured = File.read(Rails.root.join("config/storage.yml")).scan(/^([a-z_]+):/).flatten.map(&:to_sym)
      STORED_FILE_PROVIDER_CONFIG.each_value do |config|
        expect(config[:fallback].nil? || config[:active].include?(config[:fallback])).to be(true)
        config[:active].each do |provider|
          expect(STORED_FILE_ATTACHMENTS_BY_PROVIDER.keys).to include(provider)
          expect(configured).to include(provider)
        end
      end
    end
  end

  describe ".replication_status" do
    it "reports counts, percent copied, pace and ETA for a provider" do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      stub_const("STORAGE_REPLICATION_RECORDS_PER_MINUTE", 10)
      sf = build_file
      sf.file.attach(**pdf_attach)
      sf.save!

      status = described_class.replication_status(:local)
      missing = described_class.missing_replica_count(:local)
      total = described_class.count

      expect(status[:provider]).to eq(:local)
      expect(status[:total_files]).to eq(total)
      expect(status[:missing_files]).to eq(missing)
      expect(status[:copied_files]).to eq(total - missing)
      expect(status[:percent_copied]).to eq(((total - missing) * 100.0 / total).round(2))
      expect(status[:records_per_minute]).to eq(10)
      expect(status[:estimated_minutes_remaining]).to eq((missing / 10.0).ceil)
    end
  end

  describe "#replication_status" do
    it "lists present and missing active providers for the record" do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      sf = build_file
      sf.file.attach(**pdf_attach)
      sf.save!

      expect(sf.replication_status).to eq({ present_providers: %i[test], missing_providers: %i[local] })
      expect(sf.replication_complete?).to be(false)

      sf.replicate_missing_providers!
      local_blob = sf.local_attachment.blob
      expect(sf.replication_status).to eq({ present_providers: %i[test local], missing_providers: [] })
      expect(sf.replication_complete?).to be(true)

      sf.destroy!
      local_blob.service.delete(local_blob.key)
    end
  end
end
