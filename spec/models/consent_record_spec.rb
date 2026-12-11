require 'rails_helper'

RSpec.describe ConsentRecord, type: :model do
  let(:user) { create(:user) }

  describe ".record_signup_acceptances!" do
    it "records both required acceptances and no marketing row by default" do
      ConsentRecord.record_signup_acceptances!(user, locale: "en", source: "spec")

      expect(user.consent_records.where(policy_key: "privacy_policy", action: "accepted")).to exist
      expect(user.consent_records.where(policy_key: "terms_of_service", action: "accepted")).to exist
      expect(user.consent_records.where(policy_key: "marketing")).not_to exist
      expect(ConsentRecord.pending_reacceptance?(user)).to be(false)
    end

    it "is idempotent for the required acceptances" do
      ConsentRecord.record_signup_acceptances!(user, locale: "en", source: "spec")

      expect {
        ConsentRecord.record_signup_acceptances!(user, locale: "en", source: "google_oauth")
      }.not_to change(described_class, :count)
    end

    it "records marketing granted only when opted in" do
      ConsentRecord.record_signup_acceptances!(user, locale: "vi", source: "spec", marketing: true)

      record = user.consent_records.find_by(policy_key: "marketing")
      expect(record.action_granted?).to be(true)
      expect(record.locale).to eq("vi")
      expect(ConsentRecord.granted?(user, "marketing")).to be(true)
    end
  end

  describe "grant / withdraw lifecycle" do
    it "withdrawal is the latest event and clears granted?" do
      ConsentRecord.record!(user: user, policy_key: "marketing", action: :granted, source: "spec")
      ConsentRecord.record!(user: user, policy_key: "marketing", action: :withdrawn, source: "spec")

      expect(ConsentRecord.granted?(user, "marketing")).to be(false)
      expect(ConsentRecord.current_for(user, "marketing").action_withdrawn?).to be(true)
    end
  end

  describe "validations (failure contract)" do
    it "rejects an unknown policy key and creates no row" do
      expect {
        described_class.record!(user: user, policy_key: "unknown_purpose", action: :granted, source: "spec")
      }.to raise_error(ActiveRecord::RecordInvalid)
      expect(described_class.where(user: user)).not_to exist
    end

    it "rejects an unknown source" do
      record = described_class.new(user: user, policy_key: "marketing", policy_version: PRIVACY_POLICY_VERSION, action: :granted, source: "carrier_pigeon")

      expect(record).not_to be_valid
      expect(record.errors[:source]).to be_present
    end
  end

  describe "tombstone retention" do
    it "keeps consent rows with the opaque user_id after the user is destroyed" do
      ConsentRecord.record_signup_acceptances!(user, locale: "en", source: "spec")
      user_id = user.id

      user.destroy!

      rows = ConsentRecord.where(user_id: user_id)
      expect(rows.count).to eq(2)
      expect(rows.first.user).to be_nil
    end
  end

  describe "policy version guard" do
    it "matches the version published in the JS legal content module" do
      js = File.read(Rails.root.join("app/javascript/controllers/helpers/legal_content.js"))

      expect(js).to include(%(LEGAL_POLICY_VERSION = "#{PRIVACY_POLICY_VERSION}"))
      expect(js).not_to include("[VERIFY")
      expect(PRIVACY_POLICY_VERSION).to eq(TERMS_POLICY_VERSION)
    end
  end
end
