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
    end
  end
end
