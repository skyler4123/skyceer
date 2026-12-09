# frozen_string_literal: true

require "rails_helper"

RSpec.describe Ai::Chat::Config do
  it "uses the dedicated chat model" do
    expect(described_class::MODEL).to eq("gemini-3.5-flash-lite")
  end

  it "returns that model in the internal payload" do
    company = create(:company)

    payload = described_class.payload(user: company.user, company: company)

    expect(payload[:provider]).to eq("gemini")
    expect(payload[:model]).to eq("gemini-3.5-flash-lite")
  end

  it "tells the assistant how to answer recording questions" do
    expect(described_class::SYSTEM_PROMPT).to include(
      "questions are recorded",
      "answers are not stored"
    )
  end
end
