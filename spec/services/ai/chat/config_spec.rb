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

  describe "usage limits" do
    it "caps questions per minute and per company-local day" do
      expect(described_class::REQUESTS_PER_MINUTE).to eq(5)
      expect(described_class::QUESTIONS_PER_DAY).to eq(50)
    end

    it "builds the burst-limit message" do
      expect(described_class.minute_limit_message).to eq(
        "You're sending questions too quickly. Wait a minute and try again."
      )
    end

    it "builds the daily-limit message with the configured cap" do
      expect(described_class.daily_limit_message).to include(
        "50 questions",
        "Try again tomorrow"
      )
    end
  end
end
