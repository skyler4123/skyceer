require 'rails_helper'

RSpec.describe Legal::ContentService do
  it "returns the English privacy document with sibling title and constant version" do
    doc = described_class.call(locale: "en", policy_key: "privacy_policy")

    expect(doc[:title]).to eq("Privacy Policy")
    expect(doc[:version]).to eq(PRIVACY_POLICY_VERSION)
    expect(doc[:locale]).to eq("en")
    expect(doc[:other_title]).to eq("Terms of Service")
    expect(doc[:markdown]).to include("## Who we are")
  end

  it "falls back to English for an unsupported locale" do
    doc = described_class.call(locale: "fr", policy_key: "terms_of_service")

    expect(doc[:locale]).to eq("en")
    expect(doc[:title]).to eq("Terms of Service")
  end

  it "fails for an unknown policy key" do
    expect { described_class.call(locale: "en", policy_key: "nope") }
      .to raise_error(Legal::ContentService::Error, /unknown policy/)
  end
end
