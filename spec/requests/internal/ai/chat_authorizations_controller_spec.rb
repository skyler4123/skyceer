# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Internal::Ai::ChatAuthorizations", type: :request do
  let(:company) { create(:company) }
  let(:user) { company.user }
  let(:employee) { company.employees.find_by(user: user) }
  let(:token) do
    Ai::Chat::Token.issue(employee: employee, company: company)
  end
  let(:headers) do
    {
      "X-Internal-Auth" => AI_INTERNAL_SECRET,
      "Authorization" => "Bearer #{token}"
    }
  end

  def post_authorize(override: {})
    post internal_ai_chat_authorize_path, headers: headers.merge(override)
  end

  it "returns the employee and company for a valid token" do
    post_authorize

    expect(response).to have_http_status(:ok)
    expect(response.headers["Cache-Control"]).to include("no-store")
    expect(response.parsed_body).to eq(
      "employee_id" => employee.id,
      "company_id" => company.id,
      "conversation_id" => nil
    )
  end

  it "returns the conversation for a token carrying an owned conv claim" do
    conversation = AiChatConversation.create!(company: company, employee: employee)
    conv_token = Ai::Chat::Token.issue(
      employee: employee, company: company, conversation_id: conversation.id
    )

    post_authorize(override: { "Authorization" => "Bearer #{conv_token}" })

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body["conversation_id"]).to eq(conversation.id)
  end

  it "rejects a token carrying a foreign conv claim" do
    other_company = create(:company)
    foreign = AiChatConversation.create!(company: other_company)
    foreign_token = Ai::Chat::Token.issue(
      employee: employee, company: company, conversation_id: foreign.id
    )

    post_authorize(override: { "Authorization" => "Bearer #{foreign_token}" })

    expect(response).to have_http_status(:unauthorized)
    expect(response.parsed_body["errors"]).to eq([ "Unauthorized." ])
  end

  it "carries no conversation and no provider key" do
    post_authorize

    expect(response.parsed_body).not_to have_key("api_key")
    expect(response.parsed_body).not_to have_key("system_prompt")
    expect(response.parsed_body).not_to have_key("model")
  end

  it "rejects a missing internal secret" do
    post_authorize(override: { "X-Internal-Auth" => nil })

    expect(response).to have_http_status(:unauthorized)
  end

  it "rejects a wrong internal secret" do
    post_authorize(override: { "X-Internal-Auth" => "wrong-secret" })

    expect(response).to have_http_status(:unauthorized)
  end

  it "rejects a missing bearer token" do
    post_authorize(override: { "Authorization" => nil })

    expect(response).to have_http_status(:unauthorized)
  end

  it "rejects an expired bearer token" do
    expired = Ai::Chat::Token.issue(
      employee: employee,
      company: company,
      now: Time.current - Ai::Chat::Config::TOKEN_TTL - 5
    )

    post_authorize(override: { "Authorization" => "Bearer #{expired}" })

    expect(response).to have_http_status(:unauthorized)
  end

  it "rejects a token whose employee no longer belongs to the company" do
    other_company = create(:company)
    other_employee = other_company.employees.find_by(user: other_company.user)
    mismatched = Ai::Chat::Token.issue(
      employee: other_employee,
      company: company
    )

    post_authorize(override: { "Authorization" => "Bearer #{mismatched}" })

    expect(response).to have_http_status(:unauthorized)
  end

  it "reports an unconfigured provider" do
    stub_const("GEMINI_API_KEY", nil)

    post_authorize

    expect(response).to have_http_status(:service_unavailable)
    expect(response.parsed_body["errors"].join).to include("not configured")
  end

  context "when the company is suspended" do
    before { company.update!(workflow_status: :suspend) }

    it "refuses the stream" do
      post_authorize

      expect(response).to have_http_status(:forbidden)
      expect(response.parsed_body["errors"].join).to include("suspended")
    end
  end
end
