# frozen_string_literal: true

require "rails_helper"

RSpec.describe Ai::Chat::Token do
  let(:company) { create(:company) }
  let(:user) { company.user }
  let(:employee) { company.employees.find_by(user: user) }
  let(:now) { Time.zone.parse("2026-12-08 10:00:00") }

  describe ".issue" do
    it "returns a signed token carrying the employee and company claims" do
      token = described_class.issue(employee: employee, company: company, now: now)
      claims = described_class.verify(token, now: now)

      expect(token).to start_with("v2.")
      expect(claims).to include(
        "aud" => "ai-chat",
        "emp" => employee.id,
        "cid" => company.id
      )
      expect(claims).not_to have_key("sub")
      expect(claims).not_to have_key("conv")
      expect(claims).not_to have_key("lang")
      expect(claims["exp"]).to eq((now + Ai::Chat::Config::TOKEN_TTL).to_i)
      expect(claims["jti"]).to be_present
    end

    it "carries conversation and language claims when given" do
      conversation_id = SecureRandom.uuid
      token = described_class.issue(
        employee: employee, company: company, now: now,
        conversation_id: conversation_id, language: "vi"
      )
      claims = described_class.verify(token, now: now)

      expect(claims).to include("conv" => conversation_id, "lang" => "vi")
    end

    it "still verifies a legacy token without conv/lang claims" do
      legacy_issue = +""
      claims = {
        "aud" => "ai-chat", "emp" => employee.id, "cid" => company.id,
        "iat" => now.to_i, "exp" => now.to_i + 60, "jti" => SecureRandom.uuid
      }
      payload = Base64.urlsafe_encode64(JSON.generate(claims), padding: false)
      signature = OpenSSL::HMAC.hexdigest("SHA256", AI_STREAM_TOKEN_SECRET, payload)
      legacy_issue << "v2.#{payload}.#{signature}"

      expect(described_class.verify(legacy_issue, now: now)).to include("emp" => employee.id)
    end
  end

  describe ".verify" do
    let(:token) { described_class.issue(employee: employee, company: company, now: now) }

    it "rejects a tampered payload" do
      version, payload, signature = token.split(".")
      forged = Base64.urlsafe_encode64(
        JSON.generate(JSON.parse(Base64.urlsafe_decode64(payload)).merge("emp" => SecureRandom.uuid)),
        padding: false
      )

      expect(described_class.verify("#{version}.#{forged}.#{signature}", now: now)).to be_nil
    end

    it "rejects a tampered signature" do
      version, payload, = token.split(".")

      expect(described_class.verify("#{version}.#{payload}.deadbeef", now: now)).to be_nil
    end

    it "rejects an expired token" do
      expect(
        described_class.verify(token, now: now + Ai::Chat::Config::TOKEN_TTL + 1)
      ).to be_nil
    end

    it "rejects a token for another audience" do
      other = described_class.issue(
        employee: employee, company: company, now: now, audience: "something-else"
      )

      expect(described_class.verify(other, now: now)).to be_nil
    end

    it "rejects a malformed token without raising" do
      [ "", "v1", "v1.payload", "v2.a.b", "v1.." ].each do |malformed|
        expect(described_class.verify(malformed, now: now)).to be_nil
      end
    end
  end
end
