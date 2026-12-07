# frozen_string_literal: true

require "rails_helper"

RSpec.describe Ai::Chat::InternalSignature do
  let(:secret) { "internal-secret" }
  let(:timestamp) { Time.current.to_i.to_s }
  let(:method) { "GET" }
  let(:path) { "/internal/ai/sessions/abc" }
  let(:body) { "" }

  def signature_for(**overrides)
    described_class.signature_for(
      secret: secret,
      timestamp: timestamp,
      method: method,
      path: path,
      body: body,
      **overrides
    )
  end

  it "accepts a signature over timestamp, method, path, and body digest" do
    expect(
      described_class.valid?(
        secret: secret,
        timestamp: timestamp,
        signature: signature_for,
        method: method,
        path: path,
        body: body
      )
    ).to be(true)
  end

  it "rejects a stale timestamp" do
    stale = (Time.current - described_class::WINDOW_SECONDS - 1).to_i.to_s

    expect(
      described_class.valid?(
        secret: secret,
        timestamp: stale,
        signature: described_class.signature_for(
          secret: secret, timestamp: stale, method: method, path: path, body: body
        ),
        method: method,
        path: path,
        body: body
      )
    ).to be(false)
  end

  it "rejects a tampered path" do
    expect(
      described_class.valid?(
        secret: secret,
        timestamp: timestamp,
        signature: signature_for,
        method: method,
        path: "/internal/ai/sessions/other",
        body: body
      )
    ).to be(false)
  end

  it "rejects a blank or malformed signature" do
    expect(
      described_class.valid?(
        secret: secret, timestamp: timestamp, signature: "", method: method, path: path, body: body
      )
    ).to be(false)
  end

  it "rejects a body mismatch" do
    expect(
      described_class.valid?(
        secret: secret,
        timestamp: timestamp,
        signature: signature_for,
        method: method,
        path: path,
        body: "tampered"
      )
    ).to be(false)
  end
end
