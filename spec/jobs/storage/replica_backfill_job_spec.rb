# frozen_string_literal: true

require "rails_helper"

RSpec.describe Storage::ReplicaBackfillJob do
  let!(:company) { create(:company) }
  let!(:folder) { Folder.create!(company: company, name: "Bucket-A") }

  def pdf_attach(name = "doc.pdf")
    { io: Rails.root.join("faker/files/Untitled spreadsheet - Sheet1.pdf").open, filename: name, content_type: "application/pdf" }
  end

  it "runs on the storage_replication queue" do
    expect(described_class.queue_name).to eq("storage_replication")
  end

  it "enqueues a replica job per incomplete record only", :active_job do
    stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
    stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)
    incomplete = StoredFile.new(company: company, folder: folder, name: "a.pdf")
    incomplete.file.attach(**pdf_attach)
    incomplete.save!
    complete = StoredFile.new(company: company, folder: folder, name: "b.pdf")
    complete.file.attach(**pdf_attach)
    complete.save!
    complete.replicate_missing_providers!
    complete_local_blob = complete.local_attachment.blob

    expect { described_class.perform_now }
      .to have_enqueued_job(Storage::ReplicaJob).with(incomplete.id)
    expect { described_class.perform_now }
      .not_to have_enqueued_job(Storage::ReplicaJob).with(complete.id)

    incomplete.destroy!
    complete.destroy!
    complete_local_blob.service.delete(complete_local_blob.key)
  end
end
