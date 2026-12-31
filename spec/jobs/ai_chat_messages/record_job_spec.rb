# frozen_string_literal: true

require "rails_helper"

RSpec.describe AiChatMessages::RecordJob, type: :job do
  let(:company) { create(:company) }
  let(:employee) { company.employees.first }
  let!(:conversation) { AiChatConversation.create!(company: company, employee: employee, language: "en") }
  let(:args) do
    {
      ai_chat_conversation_id: conversation.id,
      company_id: company.id,
      employee_id: employee.id,
      content: "How do I add a branch?",
      language: "en",
      model: Ai::Chat::Config::MODEL,
      token_jti: SecureRandom.uuid,
      received_at: Time.current
    }
  end

  it "creates the user message under the conversation and bumps counters" do
    expect { described_class.perform_now(**args) }.to change(AiChatMessage, :count).by(1)

    message = AiChatMessage.last
    expect(message.ai_chat_conversation).to eq(conversation)
    expect(message.company).to eq(company)
    expect(message.employee).to eq(employee)
    expect(message.content).to eq("How do I add a branch?")
    expect(message.role).to eq("user")
    expect(message.source_token_jti).to eq(args[:token_jti])
    expect(message.metadata["model"]).to eq(Ai::Chat::Config::MODEL)

    conversation.reload
    expect(conversation.message_count).to eq(1)
    expect(conversation.last_message_at).to be_present
  end

  it "is idempotent for the same token jti and keeps the first content" do
    described_class.perform_now(**args)

    expect { described_class.perform_now(**args.merge(content: "Forged replay")) }
      .not_to change(AiChatMessage, :count)

    expect(AiChatMessage.last.content).to eq("How do I add a branch?")
    expect(conversation.reload.message_count).to eq(1)
  end

  it "discards silently when the conversation is gone" do
    expect { described_class.perform_now(**args.merge(ai_chat_conversation_id: SecureRandom.uuid)) }
      .not_to change(AiChatMessage, :count)
  end

  it "discards when company or employee do not match the conversation" do
    expect { described_class.perform_now(**args.merge(company_id: SecureRandom.uuid)) }
      .not_to change(AiChatMessage, :count)
    expect { described_class.perform_now(**args.merge(employee_id: SecureRandom.uuid)) }
      .not_to change(AiChatMessage, :count)
  end

  it "enqueues on the low-priority queue with the configured priority" do
    SolidQueue::Job.delete_all

    described_class.set(queue: :ai_chat_messages, priority: Ai::Chat::Config::MESSAGE_RECORD_PRIORITY)
                   .perform_later(**args)

    job = SolidQueue::Job.last
    expect(job.queue_name).to eq("ai_chat_messages")
    expect(job.priority).to eq(Ai::Chat::Config::MESSAGE_RECORD_PRIORITY)
    expect(Ai::Chat::Config::MESSAGE_RECORD_PRIORITY).to be > 0
  end
end
