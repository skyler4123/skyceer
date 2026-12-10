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

  it "returns the runtime payload the streamer caches, without a prompt" do
    payload = described_class.runtime_payload

    expect(payload).to include(
      provider: "gemini",
      model: "gemini-3.5-flash-lite",
      api_key: GEMINI_API_KEY,
      base_url: GEMINI_API_BASE_URL,
      max_output_tokens: described_class::MAX_OUTPUT_TOKENS,
      temperature: described_class::TEMPERATURE
    )
    expect(payload).not_to have_key(:system_prompt)
  end

  it "fingerprints the key without exposing it" do
    fingerprint = described_class.api_key_fingerprint

    expect(fingerprint).to eq(Digest::SHA256.hexdigest(GEMINI_API_KEY)[0, 8])
    expect(fingerprint).not_to eq(GEMINI_API_KEY)
    expect(described_class.runtime_payload[:config_version]).to eq(fingerprint)
  end

  it "reports no fingerprint when the key is absent" do
    stub_const("GEMINI_API_KEY", nil)

    expect(described_class.api_key_fingerprint).to be_nil
    expect(described_class).not_to be_configured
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
