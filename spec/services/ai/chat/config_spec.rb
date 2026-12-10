# frozen_string_literal: true

require "rails_helper"

RSpec.describe Ai::Chat::Config do
  it "uses the dedicated chat model" do
    expect(described_class::MODEL).to eq("gemini-3.5-flash-lite")
  end

  it "returns that model and the composed documentation prompt in the internal payload" do
    company = create(:company)
    messages = [ { role: "user", content: "Where do I manage roles?" } ]
    allow(Chatbot::Prompt).to receive(:build)
      .with(messages: messages)
      .and_return("composed documentation prompt")

    payload = described_class.payload(user: company.user, company: company, messages: messages)

    expect(payload[:provider]).to eq("gemini")
    expect(payload[:model]).to eq("gemini-3.5-flash-lite")
    expect(payload[:system_prompt]).to eq("composed documentation prompt")
  end

  it "builds the prompt even when the caller has no messages" do
    company = create(:company)
    allow(Chatbot::Prompt).to receive(:build)
      .with(messages: [])
      .and_return("base documentation prompt")

    payload = described_class.payload(user: company.user, company: company)

    expect(payload[:system_prompt]).to eq("base documentation prompt")
  end

  it "keeps an identity fallback for an unreadable corpus" do
    expect(described_class::SYSTEM_PROMPT).to eq(Chatbot::Prompt::IDENTITY_PROMPT)
    expect(described_class::SYSTEM_PROMPT).to include(
      "questions are recorded",
      "answers are not stored",
      "no product documentation"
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
