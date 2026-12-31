# frozen_string_literal: true

require "rails_helper"

RSpec.describe AiChatConversations::PruneEmptyJob, type: :job do
  let(:company) { create(:company) }

  it "deletes only old conversations without messages" do
    stale_empty = AiChatConversation.create!(company: company, created_at: 2.days.ago)
    fresh_empty = AiChatConversation.create!(company: company, created_at: 1.hour.ago)
    stale_with_message = AiChatConversation.create!(company: company, created_at: 2.days.ago)
    AiChatMessage.create!(company: company, content: "Old question", ai_chat_conversation: stale_with_message)

    expect { described_class.perform_now }
      .to change(AiChatConversation, :count).by(-1)

    expect(AiChatConversation.exists?(stale_empty.id)).to be(false)
    expect(AiChatConversation.exists?(fresh_empty.id)).to be(true)
    expect(AiChatConversation.exists?(stale_with_message.id)).to be(true)
  end

  it "is idempotent on a second run" do
    AiChatConversation.create!(company: company, created_at: 2.days.ago)

    described_class.perform_now

    expect { described_class.perform_now }.not_to change(AiChatConversation, :count)
  end
end
