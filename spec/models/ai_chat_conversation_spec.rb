# frozen_string_literal: true

require "rails_helper"

RSpec.describe AiChatConversation, type: :model do
  let(:company) { create(:company) }
  let(:employee) { company.employees.first }
  let(:attrs) do
    {
      company: company,
      employee: employee,
      language: "en",
      metadata: { "model" => "gemini-test" }
    }
  end

  it "is valid with a company and employee" do
    expect(described_class.new(attrs)).to be_valid
  end

  it "is invalid without a company" do
    conversation = described_class.new(attrs.merge(company: nil))

    expect(conversation).not_to be_valid
    expect(conversation.errors[:company]).to be_present
  end

  it "rejects a language outside PUBLISHED_LOCALES on create" do
    conversation = described_class.new(attrs.merge(language: "fr"))

    expect(conversation).not_to be_valid
    expect(conversation.errors[:language]).to be_present
  end

  it "defaults triage_status to unreviewed and message_count to zero" do
    conversation = described_class.create!(attrs)

    expect(conversation.triage_status).to eq("unreviewed")
    expect(conversation.message_count).to eq(0)
  end

  it "snapshots company_name and employee_name" do
    conversation = described_class.create!(attrs)

    expect(conversation.company_name).to eq(company.name)
    expect(conversation.employee_name).to eq(employee.name)
  end

  it "normalizes labels by trimming, downcasing, deduping, and dropping blanks" do
    conversation = described_class.create!(attrs.merge(labels: [ " Docs-Gap ", "docs-gap", "BUG", "" ]))

    expect(conversation.labels).to eq(%w[docs-gap bug])
  end

  it "caps a label at 40 characters and keeps at most 12 labels" do
    labels = (1..15).map { |index| "label-#{index}" }
    conversation = described_class.create!(attrs.merge(labels: [ "a" * 50 ] + labels))

    expect(conversation.labels.first).to eq("a" * 40)
    expect(conversation.labels.size).to eq(described_class::MAX_LABELS)
  end

  it "groups label counts across conversations, highest first" do
    described_class.create!(attrs.merge(labels: %w[docs-gap]))
    described_class.create!(attrs.merge(labels: %w[docs-gap bug]))

    expect(described_class.label_counts).to eq([
      { label: "docs-gap", count: 2 },
      { label: "bug", count: 1 }
    ])
  end

  it "breaks label-count ties alphabetically" do
    described_class.create!(attrs.merge(labels: %w[zebra apple]))
    described_class.create!(attrs.merge(labels: %w[apple zebra mango]))

    expect(described_class.label_counts).to eq([
      { label: "apple", count: 2 },
      { label: "zebra", count: 2 },
      { label: "mango", count: 1 }
    ])
  end

  it "fails without a message when destroyed" do
    conversation = described_class.create!(attrs)
    message = AiChatMessage.create!(
      company: company, employee: employee, content: "How do I add a branch?", ai_chat_conversation: conversation
    )

    expect(conversation.ai_chat_messages).to eq([ message ])
    expect(message.ai_chat_conversation).to eq(conversation)

    expect { conversation.destroy! }.to change(AiChatMessage, :count).by(-1)
  end

  it "requires a conversation for messages" do
    message = AiChatMessage.new(company: company, employee: employee, content: "How do I add a branch?")

    expect(message).not_to be_valid
    expect(message.errors[:ai_chat_conversation]).to be_present
  end

  it "is dependent-destroyed from company" do
    # A factory company cannot be destroyed wholesale (unrelated restrict
    # dependents), so pin the cascade contract on the association itself;
    # the ai_chat_conversation -> ai_chat_messages cascade is proven above.
    association = Company.reflect_on_association(:ai_chat_conversations)

    expect(association.options[:dependent]).to eq(:destroy)
  end

  it "nullifies employee on employee destroy but keeps the snapshot" do
    member = create(:employee, company: company)
    conversation = described_class.create!(attrs.merge(employee: member))

    member.destroy!

    conversation.reload
    expect(conversation.employee_id).to be_nil
    expect(conversation.employee_name).to eq(member.name)
  end
end
