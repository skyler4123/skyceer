# frozen_string_literal: true

require "rails_helper"

RSpec.describe Ai::Chat::TokenService do
  let(:user) { create(:user) }
  let(:company) { create(:company) }
  let(:employee) { create(:employee, company: company, user: user) }

  def decode(token, **options)
    JWT.decode(token, AI_STREAM_JWT_SECRET, true, { algorithm: "HS256" }.merge(options)).first
  end

  it "signs a 90-second ai-stream token with the required claims" do
    freeze_time do
      result = described_class.issue(
        user: user,
        company: company,
        employee: employee,
        session_id: "session-1",
        tab_id: "tab-1"
      )

      claims = decode(result.token, verify_aud: true, aud: "ai-stream")

      expect(claims["sub"]).to eq(user.id)
      expect(claims["company_id"]).to eq(company.id)
      expect(claims["employee_id"]).to eq(employee.id)
      expect(claims["session_id"]).to eq("session-1")
      expect(claims["tab_id"]).to eq("tab-1")
      expect(claims["aud"]).to eq("ai-stream")
      expect(claims["exp"] - claims["iat"]).to eq(AI_CHAT_TOKEN_TTL)
      expect(result.expires_at.to_i).to eq(claims["exp"])
    end
  end

  it "rejects a token with the wrong audience" do
    claims = {
      sub: user.id,
      company_id: company.id,
      employee_id: employee.id,
      session_id: "session-1",
      tab_id: "tab-1",
      aud: "other",
      iat: Time.current.to_i,
      exp: 90.seconds.from_now.to_i
    }
    token = JWT.encode(claims, AI_STREAM_JWT_SECRET, "HS256")

    expect do
      decode(token, verify_aud: true, aud: "ai-stream")
    end.to raise_error(JWT::InvalidAudError)
  end

  it "rejects a token after it expires" do
    result = described_class.issue(
      user: user,
      company: company,
      employee: employee,
      session_id: "session-1",
      tab_id: "tab-1"
    )

    travel(AI_CHAT_TOKEN_TTL + 1) do
      expect { decode(result.token) }.to raise_error(JWT::ExpiredSignature)
    end
  end
end
