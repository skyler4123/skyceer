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
      conversation: conversation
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

  it "defaults role to user and triage_status to unreviewed" do
    message = described_class.create!(attrs)

    expect(message.role).to eq("user")
    expect(message.triage_status).to eq("unreviewed")
  end

  it "snapshots company_name and employee_name" do
    message = described_class.create!(attrs)

    expect(message.company_name).to eq(company.name)
    expect(message.employee_name).to eq(employee.name)
  end

  it "normalizes labels by trimming, downcasing, deduping, and dropping blanks" do
    message = described_class.create!(attrs.merge(labels: [ " Docs-Gap ", "docs-gap", "BUG", "" ]))

    expect(message.labels).to eq(%w[docs-gap bug])
  end

  it "caps a label at 40 characters" do
    message = described_class.create!(attrs.merge(labels: [ "a" * 50 ]))

    expect(message.labels).to eq([ "a" * 40 ])
  end

  it "keeps at most 12 labels" do
    labels = (1..15).map { |index| "label-#{index}" }
    message = described_class.create!(attrs.merge(labels: labels))

    expect(message.labels.size).to eq(described_class::MAX_LABELS)
    expect(message.labels).to eq(labels.first(12))
  end

  it "computes the same fingerprint for case and punctuation variants" do
    one = described_class.fingerprint_for("How do I add a branch?")
    two = described_class.fingerprint_for("how do I add a branch")

    expect(one).to eq(two)
    expect(one).to match(/\A[0-9a-f]{64}\z/)
  end

  it "groups label counts across messages, highest first" do
    described_class.create!(attrs.merge(labels: %w[docs-gap]))
    described_class.create!(attrs.merge(labels: %w[docs-gap bug]))

    expect(described_class.label_counts).to eq([
      { label: "docs-gap", count: 2 },
      { label: "bug", count: 1 }
    ])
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
