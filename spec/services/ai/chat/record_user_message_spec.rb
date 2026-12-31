# frozen_string_literal: true

require "rails_helper"

RSpec.describe Ai::Chat::RecordUserMessage do
  let(:company) { create(:company) }
  let(:employee) { company.employees.find_by(user: company.user) }
  let!(:conversation) { AiChatConversation.create!(company: company, employee: employee) }
  let(:claims) do
    {
      "emp" => employee.id, "cid" => company.id, "conv" => conversation.id,
      "lang" => "vi", "jti" => SecureRandom.uuid
    }
  end

  before { SolidQueue::Job.delete_all }

  it "enqueues the record job for a valid claim set" do
    expect { described_class.call(claims: claims, content: "How do I add a branch?") }
      .to change(SolidQueue::Job, :count).by(1)

    result = described_class.call(claims: claims, content: "Second question")
    expect(result[:success]).to be(true)
    expect(result[:job_id]).to be_present
  end

  it "fails without enqueueing when the conversation is foreign" do
    foreign_claims = claims.merge("conv" => SecureRandom.uuid)

    result = nil
    expect { result = described_class.call(claims: foreign_claims, content: "Hi") }
      .not_to change(SolidQueue::Job, :count)

    expect(result).to include(success: false, errors: [ "Unauthorized." ])
  end

  it "fails without enqueueing for blank content" do
    result = nil
    expect { result = described_class.call(claims: claims, content: "  ") }
      .not_to change(SolidQueue::Job, :count)

    expect(result[:success]).to be(false)
    expect(result[:errors]).to include("Content can't be blank")
  end

  it "fails without enqueueing for a suspended company" do
    company.update!(workflow_status: :suspend)

    result = nil
    expect { result = described_class.call(claims: claims, content: "Hi") }
      .not_to change(SolidQueue::Job, :count)

    expect(result[:success]).to be(false)
    expect(result[:errors]).to be_present
  end

  it "is a no-op success when the token carries no conversation (staff)" do
    result = nil
    expect { result = described_class.call(claims: claims.except("conv"), content: "Staff testing") }
      .not_to change(SolidQueue::Job, :count)

    expect(result).to include(success: true, noop: true)
  end
end
