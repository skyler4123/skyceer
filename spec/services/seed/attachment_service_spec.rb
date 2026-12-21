require "rails_helper"

RSpec.describe Seed::AttachmentService do
  describe ".attach" do
    it "attaches files without generating blob URLs" do
      employee = create(:employee)
      allow(Rails.application.routes.url_helpers).to receive(:rails_blob_url)
        .and_raise(NoMethodError, "undefined method 'rails_blob_url'")

      expect {
        described_class.attach(record: employee, relation: :avatar_attachment, number: 1)
      }.not_to raise_error

      expect(employee.reload.avatar_attachment).to be_attached
      expect(employee.avatar_attachment.blob.service.exist?(employee.avatar_attachment.blob.key)).to be(true)
    end

    it "uploads and re-verifies when the stored object is missing after attach" do
      employee = create(:employee)
      verifies = 0
      allow_any_instance_of(ActiveStorage::Service::DiskService).to receive(:exist?).and_wrap_original do |original, *args|
        verifies += 1
        verifies == 1 ? false : original.call(*args)
      end

      described_class.attach(record: employee, relation: :avatar_attachment, number: 1)

      expect(verifies).to eq(2)
      expect(employee.reload.avatar_attachment).to be_attached
    end

    it "raises and leaves no attachment when the stored object stays missing" do
      employee = create(:employee)
      allow_any_instance_of(ActiveStorage::Service::DiskService).to receive(:exist?).and_return(false)

      expect {
        described_class.attach(record: employee, relation: :avatar_attachment, number: 1)
      }.to raise_error(/stored object missing/)

      expect(employee.reload.avatar_attachment).not_to be_attached
    end

    it "raises and leaves no images when a stored object stays missing" do
      employee = create(:employee)
      allow_any_instance_of(ActiveStorage::Service::DiskService).to receive(:exist?).and_return(false)

      expect {
        described_class.attach(record: employee, relation: :image_attachments, number: 2)
      }.to raise_error(/stored object missing/)

      expect(employee.reload.image_attachments).to be_empty
    end
  end
end
