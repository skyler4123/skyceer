# frozen_string_literal: true

require "rails_helper"

RSpec.describe Ai::StreamerClient, :webmock, type: :service do
  it "lets a connection check outlast the streamer's provider budget" do
    # Go bounds /internal/ai/check at 20s (config pull + provider /models).
    expect(described_class::CHECK_READ_TIMEOUT_SECONDS).to be > 20
  end

  it "keeps the admin status read short" do
    expect(described_class::STATUS_READ_TIMEOUT_SECONDS).to be < 10
  end

  it "returns nil instead of raising when the streamer is unreachable" do
    stub_request(:get, "#{AI_STREAM_INTERNAL_URL}/internal/ai/status")
      .to_raise(Faraday::ConnectionFailed.new("down"))

    expect(described_class.new.status).to be_nil
  end

  it "maps an unreachable check to a safe error" do
    stub_request(:post, "#{AI_STREAM_INTERNAL_URL}/internal/ai/check")
      .to_raise(Faraday::ConnectionFailed.new("down"))

    expect { described_class.new.check(provider_key: "gemini") }
      .to raise_error(described_class::Error, /unreachable/)
  end
end
