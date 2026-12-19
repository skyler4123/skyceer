# frozen_string_literal: true

require "rails_helper"

RSpec.describe Storage::ReplicaBackfillJob do
  let!(:company) { create(:company) }
  let!(:folder) { Folder.create!(company: company, name: "Bucket-A") }

  def pdf_attach(name = "doc.pdf")
    { io: Rails.root.join("faker/files/Untitled spreadsheet - Sheet1.pdf").open, filename: name, content_type: "application/pdf" }
  end

  def create_incomplete(name)
    StoredFile.new(company: company, folder: folder, name: name).tap do |record|
      record.file.attach(**pdf_attach(name))
      record.save!
    end
  end

  def enqueued_jobs_of(klass)
    ActiveJob::Base.queue_adapter.enqueued_jobs.select { |job| job[:job] == klass }
  end

  # Drop jobs enqueued while arranging records (the create callback enqueues
  # a ReplicaJob per record) so only the backfill run's jobs are counted.
  def clear_enqueued_jobs!
    ActiveJob::Base.queue_adapter.enqueued_jobs.clear
  end

  it "runs on the storage_replication queue" do
    expect(described_class.queue_name).to eq("storage_replication")
  end

  it "enqueues at most RECORDS_PER_MINUTE replica jobs, then schedules the next batch from the cursor", :active_job do
    stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
    stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
    stub_const("STORAGE_REPLICATION_RECORDS_PER_MINUTE", 2)
    records = %w[a.pdf b.pdf c.pdf].map { |name| create_incomplete(name) }
    expected_batch = StoredFile.missing_replicas.order(:id).limit(2).to_a
    clear_enqueued_jobs!

    described_class.perform_now

    expect(enqueued_jobs_of(Storage::ReplicaJob).size).to eq(2)
    expect(enqueued_jobs_of(Storage::ReplicaJob).map { |job| job[:args].first }).to match_array(expected_batch.map(&:id))
    expect(enqueued_jobs_of(Storage::ReplicaJob).map { |job| job[:priority] })
      .to eq([ JOB_PRIORITIES.fetch(:background) ] * 2)
    follow_ups = enqueued_jobs_of(described_class)
    expect(follow_ups.size).to eq(1)
    expect(follow_ups.first[:args]).to eq([ expected_batch.last.id ])
    expect(follow_ups.first[:priority]).to eq(JOB_PRIORITIES.fetch(:background))

    records.each(&:destroy!)
  end

  it "enqueues every remaining record and schedules nothing when the batch is short", :active_job do
    stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
    stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
    stub_const("STORAGE_REPLICATION_RECORDS_PER_MINUTE", 100)
    records = %w[a.pdf b.pdf].map { |name| create_incomplete(name) }
    missing_count = StoredFile.missing_replica_count(:local)
    clear_enqueued_jobs!

    described_class.perform_now

    expect(enqueued_jobs_of(Storage::ReplicaJob).size).to eq(missing_count)
    expect(enqueued_jobs_of(described_class)).to be_empty

    records.each(&:destroy!)
  end

  it "resumes after the cursor instead of restarting from the first record", :active_job do
    stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
    stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
    stub_const("STORAGE_REPLICATION_RECORDS_PER_MINUTE", 100)
    records = %w[a.pdf b.pdf].map { |name| create_incomplete(name) }
    cursor = StoredFile.missing_replicas.order(:id).first.id
    clear_enqueued_jobs!

    described_class.perform_now(cursor)

    enqueued_ids = enqueued_jobs_of(Storage::ReplicaJob).map { |job| job[:args].first }
    expect(enqueued_ids).not_to include(cursor)
    expect(enqueued_ids).to include(*records.map(&:id))

    records.each(&:destroy!)
  end

  it "does not enqueue complete records", :active_job do
    stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
    stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
    stub_const("STORAGE_REPLICATION_RECORDS_PER_MINUTE", 100)
    complete = create_incomplete("b.pdf")
    complete.replicate_missing_providers!
    complete_local_blob = complete.local_attachment.blob
    clear_enqueued_jobs!

    described_class.perform_now

    enqueued_ids = enqueued_jobs_of(Storage::ReplicaJob).map { |job| job[:args].first }
    expect(enqueued_ids).not_to include(complete.id)

    complete.destroy!
    complete_local_blob.service.delete(complete_local_blob.key)
  end
end
