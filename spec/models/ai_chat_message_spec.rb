# frozen_string_literal: true

require "rails_helper"

RSpec.describe AiChatMessage, type: :model do
  let(:company) { create(:company) }
  let(:employee) { company.employees.first }
  let(:conversation) { AiChatConversation.create!(company: company, employee: employee) }
  let(:attrs) do
    {
      company: company,
      employee: employee,
      content: "How do I add a branch?",
      ai_chat_conversation: conversation
    }
  end

  it "is valid with a company, content, and conversation id" do
    expect(described_class.new(attrs)).to be_valid
  end

  it "is invalid without content" do
    message = described_class.new(attrs.merge(content: "   "))

    expect(message).not_to be_valid
    expect(message.errors[:content]).to be_present
  end

  it "trims surrounding whitespace from content" do
    message = described_class.create!(attrs.merge(content: "  How do I add a branch?  "))

    expect(message.content).to eq("How do I add a branch?")
  end

  it "defaults role to user" do
    message = described_class.create!(attrs)

    expect(message.role).to eq("user")
  end

  it "snapshots company_name and employee_name" do
    message = described_class.create!(attrs)

    expect(message.company_name).to eq(company.name)
    expect(message.employee_name).to eq(employee.name)
  end

  it "computes the same fingerprint for case and punctuation variants" do
    one = described_class.fingerprint_for("How do I add a branch?")
    two = described_class.fingerprint_for("how do I add a branch")

    expect(one).to eq(two)
    expect(one).to match(/\A[0-9a-f]{64}\z/)
  end

  it "rejects a language outside PUBLISHED_LOCALES on create" do
    message = described_class.new(attrs.merge(language: "fr"))

    expect(message).not_to be_valid
    expect(message.errors[:language]).to be_present
  end

  it "belongs to company and employee" do
    message = described_class.create!(attrs)

    expect(message.company).to eq(company)
    expect(message.employee).to eq(employee)
  end
end
