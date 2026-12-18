require "rails_helper"

RSpec.describe Seed::AttachmentService do
  describe ".attach" do
    it "attaches files without generating blob URLs" do
      employee = create(:employee)
      allow(Rails.application.routes.url_helpers).to receive(:rails_blob_url)
        .and_raise(NoMethodError, "undefined method 'rails_blob_url'")

      expect {
        described_class.attach(record: employee, relation: :avatar, number: 1)
      }.not_to raise_error

      expect(employee.reload.avatar).to be_present
    end

    it "maps a .jpg seed image to image/jpeg so validation accepts it" do
      employee = create(:employee)
      jpg = Rails.root.join("faker/images/randoms/685-200x200.jpg").to_s
      allow(Dir).to receive(:glob).and_return([ jpg ])

      expect {
        described_class.attach(record: employee, relation: :images, number: 1)
      }.not_to raise_error

      expect(employee.reload.images.first.content_type).to eq("image/jpeg")
    end

    it "persists images in the owner's hidden system slot folder" do
      employee = create(:employee)

      described_class.attach(record: employee, relation: :images, number: 2)

      folder = employee.reload.images.first.folder
      expect(folder.system_managed?).to be true
      expect(folder.parent.name).to eq("employees")
      expect(folder.parent.parent.name).to eq(STORAGE_SYSTEM_ROOT_NAME)
      expect(folder.name).to eq("images")
    end
  end
end
