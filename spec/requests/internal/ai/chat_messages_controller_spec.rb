# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Internal::Ai::ChatMessages", type: :request do
  let(:company) { create(:company) }
  let(:user) { company.user }
  let(:employee) { company.employees.find_by(user: user) }
  let!(:conversation) { AiChatConversation.create!(company: company, employee: employee) }
  let(:token) do
    Ai::Chat::Token.issue(
      employee: employee, company: company, conversation_id: conversation.id, language: "en"
    )
  end
  let(:headers) do
    {
      "X-Internal-Auth" => AI_INTERNAL_SECRET,
      "Authorization" => "Bearer #{token}",
      "CONTENT_TYPE" => "application/json"
    }
  end

  before { SolidQueue::Job.delete_all }

  def post_ingest(body, override: {})
    post internal_ai_chat_messages_path, params: body.to_json, headers: headers.merge(override)
  end

  it "enqueues the record job and stores nothing synchronously" do
    expect { post_ingest({ content: "How do I add a branch?" }) }
      .not_to change(AiChatMessage, :count)
    expect(SolidQueue::Job.count).to eq(1)

    expect(response).to have_http_status(:accepted)
    expect(response.headers["Cache-Control"]).to include("no-store")
    expect(response.parsed_body["message"]). to eq("Question queued.")
    expect(response.parsed_body["id"]).to be_present

    job = SolidQueue::Job.last
    expect(job.queue_name).to eq("ai_chat_messages")
    expect(job.priority).to eq(Ai::Chat::Config::MESSAGE_RECORD_PRIORITY)
  end

  it "ignores spoofed tenant, conversation, and role fields in the payload" do
    other_company = create(:company)
    foreign_conversation = AiChatConversation.create!(company: other_company)

    post_ingest({
      content: "How do I add a branch?",
      company_id: other_company.id,
      conversation_id: foreign_conversation.id,
      role: "assistant"
    })
    expect(response).to have_http_status(:accepted)

    ActiveJob::Base.execute(SolidQueue::Job.last.arguments)

    message = AiChatMessage.last
    expect(message.company).to eq(company)
    expect(message.ai_chat_conversation).to eq(conversation)
    expect(message.role).to eq("user")
  end

  it "rejects a wrong internal secret without enqueueing" do
    expect { post_ingest({ content: "Hi" }, override: { "X-Internal-Auth" => "wrong" }) }
      .not_to change(SolidQueue::Job, :count)

    expect(response).to have_http_status(:unauthorized)
    expect(response.parsed_body["errors"]).to eq([ "Unauthorized." ])
  end

  it "rejects an expired token without enqueueing" do
    expired = Ai::Chat::Token.issue(
      employee: employee, company: company, conversation_id: conversation.id,
      now: Time.current - Ai::Chat::Config::TOKEN_TTL - 5
    )

    expect do
      post_ingest({ content: "Hi" }, override: { "Authorization" => "Bearer #{expired}" })
    end.not_to change(SolidQueue::Job, :count)

    expect(response).to have_http_status(:unauthorized)
  end

  it "rejects a token bound to a foreign conversation" do
    other_company = create(:company)
    foreign = AiChatConversation.create!(company: other_company)
    foreign_token = Ai::Chat::Token.issue(
      employee: employee, company: company, conversation_id: foreign.id
    )

    expect do
      post_ingest({ content: "Hi" }, override: { "Authorization" => "Bearer #{foreign_token}" })
    end.not_to change(SolidQueue::Job, :count)

    expect(response).to have_http_status(:unauthorized)
    expect(response.parsed_body["errors"]).to eq([ "Unauthorized." ])
  end

  it "refuses a suspended company" do
    company.update!(workflow_status: :suspend)

    expect { post_ingest({ content: "Hi" }) }.not_to change(SolidQueue::Job, :count)

    expect(response).to have_http_status(:forbidden)
    expect(response.parsed_body["errors"]).to be_present
  end

  it "returns 422 for blank content and stores nothing" do
    expect { post_ingest({ content: "   " }) }.not_to change(SolidQueue::Job, :count)

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.parsed_body["errors"]).to include("Content can't be blank")
  end

  it "returns 422 for overlong content and stores nothing" do
    expect { post_ingest({ content: "a" * (AiChatMessage::MAX_CONTENT_LENGTH + 1) }) }
      .not_to change(SolidQueue::Job, :count)

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.parsed_body["errors"]).to be_present
  end

  it "is a no-op 204 for a staff token without a conversation" do
    staff_token = Ai::Chat::Token.issue(employee: employee, company: company)

    expect do
      post_ingest({ content: "Staff testing" }, override: { "Authorization" => "Bearer #{staff_token}" })
    end.not_to change(SolidQueue::Job, :count)

    expect(response).to have_http_status(:no_content)
  end
end
