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
    def legal_front_matter(locale, name)
      content = File.read(Rails.root.join("config/legal", locale, "#{name}.md"))
      YAML.safe_load(content[/\A---\s*\n(.*?)\n---/m, 1])
    end

    it "matches the version published in every Markdown legal document" do
      %w[en vi].each do |locale|
        privacy = legal_front_matter(locale, "privacy")
        terms = legal_front_matter(locale, "terms")

        expect(privacy["version"]).to eq(PRIVACY_POLICY_VERSION)
        expect(privacy["policy_key"]).to eq("privacy_policy")
        expect(privacy["locale"]).to eq(locale)
        expect(terms["version"]).to eq(TERMS_POLICY_VERSION)
        expect(terms["policy_key"]).to eq("terms_of_service")
        expect(terms["locale"]).to eq(locale)
      end
      expect(PRIVACY_POLICY_VERSION).to eq(TERMS_POLICY_VERSION)
    end

    it "has no unverified placeholders in the legal documents" do
      files = Dir[Rails.root.join("config/legal/**/*.md")]

      expect(files).not_to be_empty
      files.each do |path|
        expect(File.read(path)).not_to include("[VERIFY")
      end
    end
  end
end
