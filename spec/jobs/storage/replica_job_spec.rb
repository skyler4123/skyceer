# frozen_string_literal: true

require "rails_helper"

RSpec.describe Storage::ReplicaJob do
  let!(:company) { create(:company) }
  let!(:folder) { Folder.create!(company: company, name: "Bucket-A") }

  def pdf_attach(name = "doc.pdf")
    { io: Rails.root.join("faker/files/Untitled spreadsheet - Sheet1.pdf").open, filename: name, content_type: "application/pdf" }
  end

  def build_file(**attrs)
    StoredFile.new({ company: company, folder: folder, name: "contract.pdf" }.merge(attrs))
  end

  def cleanup_record!(record)
    services = %i[local_attachment test_attachment].filter_map do |name|
      attachment = record.public_send(name)
      [ attachment.blob.service, attachment.blob.key ] if attachment.attached?
    end
    record.destroy!
    services.each { |service, key| service.delete(key) }
  end

  describe "#replicate_missing_providers! (via StoredFile)" do
    it "copies the file to a missing active provider with matching checksum and content" do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      sf = build_file
      sf.file.attach(**pdf_attach)
      sf.save!

      expect(sf.replicate_missing_providers!).to eq(%i[local])
      expect(sf.local_attachment).to be_attached
      expect(sf.local_attachment.blob.service_name).to eq("local")
      expect(sf.local_attachment.blob.checksum).to eq(sf.test_attachment.blob.checksum)
      expected = File.binread(Rails.root.join("faker/files/Untitled spreadsheet - Sheet1.pdf"))
      expect(sf.local_attachment.blob.download).to eq(expected)
      cleanup_record!(sf)
    end

    it "preserves the source content type instead of re-detecting it" do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      sf = build_file(name: "data.txt")
      sf.file.attach(io: StringIO.new("a,b\n1,2\n"), filename: "data.txt", content_type: "text/csv")
      sf.save!

      sf.replicate_missing_providers!

      expect(sf.local_attachment.blob.content_type).to eq("text/csv")
      cleanup_record!(sf)
    end

    it "is idempotent: a second run copies nothing and creates no new blob" do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      sf = build_file
      sf.file.attach(**pdf_attach)
      sf.save!
      sf.replicate_missing_providers!

      expect { expect(sf.replicate_missing_providers!).to eq([]) }
        .not_to change(ActiveStorage::Blob, :count)
      cleanup_record!(sf)
    end

    it "re-uploads to the same key when the object is missing but the attachment exists" do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      sf = build_file
      sf.file.attach(**pdf_attach)
      sf.save!
      sf.replicate_missing_providers!
      blob = sf.local_attachment.blob
      blob.service.delete(blob.key)
      expect(blob.service.exist?(blob.key)).to be(false)

      expect(sf.replicate_missing_providers!).to eq(%i[local])
      expect(sf.local_attachment.blob.id).to eq(blob.id)
      expect(blob.service.exist?(blob.key)).to be(true)
      cleanup_record!(sf)
    end

    it "copies from the only attached provider when the default copy is missing" do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      sf = build_file
      sf.local_attachment.attach(**pdf_attach)
      sf.save!

      expect(sf.replicate_missing_providers!).to eq(%i[test])
      expect(sf.test_attachment.blob.service_name).to eq("test")
      expect(sf.test_attachment.blob.checksum).to eq(sf.local_attachment.blob.checksum)
      cleanup_record!(sf)
    end

    it "attempts every missing provider, then raises the first failure" do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local amazon])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      sf = build_file
      sf.local_attachment.attach(**pdf_attach)
      sf.save!
      allow_any_instance_of(ActiveStorage::Service::S3Service).to receive(:upload).and_raise(StandardError.new("s3 boom"))

      expect { sf.replicate_missing_providers! }.to raise_error("s3 boom")
      expect(sf.test_attachment).to be_attached
      cleanup_record!(sf)
    end

    it "returns [] with a single active provider" do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      sf = build_file
      sf.file.attach(**pdf_attach)
      sf.save!

      expect(sf.replicate_missing_providers!).to eq([])
      cleanup_record!(sf)
    end
  end

  describe "job" do
    it "runs on the storage_replication queue" do
      expect(described_class.queue_name).to eq("storage_replication")
    end

    it "replicates a persisted record when performed" do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      sf = build_file
      sf.file.attach(**pdf_attach)
      sf.save!

      described_class.perform_now(sf.id)

      expect(sf.reload.local_attachment).to be_attached
      cleanup_record!(sf)
    end

    it "no-ops for a destroyed record" do
      sf = build_file
      sf.file.attach(**pdf_attach)
      sf.save!
      id = sf.id
      sf.destroy!

      expect { described_class.perform_now(id) }.not_to raise_error
    end
  end

  describe "StoredFile replication class methods" do
    it "finds records missing an active copy and counts them per provider" do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      baseline = StoredFile.missing_replica_count(:local)
      incomplete = build_file(name: "a.pdf")
      incomplete.file.attach(**pdf_attach)
      incomplete.save!
      complete = build_file(name: "b.pdf")
      complete.file.attach(**pdf_attach)
      complete.save!
      complete.replicate_missing_providers!

      expect(StoredFile.missing_replicas).to include(incomplete)
      expect(StoredFile.missing_replicas).not_to include(complete)
      expect(StoredFile.missing_replica_count(:local)).to eq(baseline + 1)
      cleanup_record!(incomplete)
      cleanup_record!(complete)
    end

    it "returns no missing replicas with a single active provider" do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      expect(StoredFile.missing_replicas.count).to eq(0)
    end

    it "enqueues the backfill job without copying inline" do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      sf = build_file
      sf.file.attach(**pdf_attach)
      sf.save!

      job = StoredFile.enqueue_missing_replicas

      expect(job.class).to eq(Storage::ReplicaBackfillJob)
      expect(job.priority).to eq(JOB_PRIORITIES.fetch(:background))
      expect(sf.reload.local_attachment).not_to be_attached
      cleanup_record!(sf)
    end

    it "backfills synchronously when asked" do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      sf = build_file
      sf.file.attach(**pdf_attach)
      sf.save!

      StoredFile.backfill_missing_replicas

      expect(sf.reload.local_attachment).to be_attached
      cleanup_record!(sf)
    end

    it "skips a provider removed from the active list while its job was queued" do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      sf = build_file
      sf.file.attach(**pdf_attach)
      sf.save!
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test])

      Storage::ReplicaJob.perform_now(sf.id)

      expect(sf.reload.local_attachment).not_to be_attached
      cleanup_record!(sf)
    end
  end

  describe ".purge_provider" do
    it "purges only that provider's copies and keeps the record and other copies" do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      sf = build_file
      sf.file.attach(**pdf_attach)
      sf.local_attachment.attach(**pdf_attach)
      sf.save!
      local_blob = sf.local_attachment.blob

      expect(StoredFile.purge_provider(:local)).to eq(1)

      sf.reload
      expect(sf.local_attachment).not_to be_attached
      expect(sf.test_attachment).to be_attached
      ActiveStorage::PurgeJob.perform_now(local_blob)
      expect(local_blob.service.exist?(local_blob.key)).to be(false)
      cleanup_record!(sf)
    end

    it "refuses the default provider" do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      expect { StoredFile.purge_provider(:test) }.to raise_error(ArgumentError, /default/)
    end

    it "refuses a provider still in the active list" do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
      expect { StoredFile.purge_provider(:local) }.to raise_error(ArgumentError, /active/)
    end

    it "refuses the fallback provider" do
      stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test])
      stub_const("STORED_FILE_FALLBACK_PROVIDER", :amazon)
      expect { StoredFile.purge_provider(:amazon) }.to raise_error(ArgumentError, /fallback/)
    end

    it "refuses an undeclared provider" do
      expect { StoredFile.purge_provider(:google) }.to raise_error(ArgumentError, /unknown provider/)
    end
  end
end
