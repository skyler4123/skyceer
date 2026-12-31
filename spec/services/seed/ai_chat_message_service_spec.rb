require "rails_helper"

RSpec.describe Seed::AiChatMessageService do
  let(:reviewer) { create(:user, :admin) }
  let!(:system_record) { System.find_or_create_by!(code: "system_global") { |s| s.name = "Spec System" } }
  let(:us_company) { create(:company).tap { |c| c.update_columns(country: Company.countries[:us]) } }
  let(:vn_company) { create(:company).tap { |c| c.update_columns(country: Company.countries[:vn]) } }
  let(:owner_only_company) { create(:company) }

  before do
    create(:employee, company: us_company)
    create(:employee, company: vn_company)
  end

  describe ".create_samples!" do
    it "creates ten rows per company" do
      described_class.create_samples!(companies: [ us_company, vn_company ], reviewers: [ reviewer ])

      expect(us_company.ai_chat_messages.count).to eq(10)
      expect(vn_company.ai_chat_messages.count).to eq(10)
    end

    it "covers every triage status once across the company's five conversations" do
      described_class.create_samples!(companies: [ us_company ], reviewers: [ reviewer ])

      AiChatConversation.triage_statuses.each_key do |status|
        expect(us_company.ai_chat_conversations.where(triage_status: status).count).to eq(1)
      end
    end

    it "uses en for a US company and vi for a VN company" do
      described_class.create_samples!(companies: [ us_company, vn_company ], reviewers: [ reviewer ])

      expect(us_company.ai_chat_messages.distinct.pluck(:language)).to eq([ "en" ])
      expect(vn_company.ai_chat_messages.distinct.pluck(:language)).to eq([ "vi" ])
    end

    it "stamps reviewer and reviewed_at only on non-unreviewed conversations" do
      described_class.create_samples!(companies: [ us_company ], reviewers: [ reviewer ])

      us_company.ai_chat_conversations.where.not(triage_status: :unreviewed).find_each do |conversation|
        expect(conversation.reviewed_by).to eq(Employees::CreateSystemEmployeeService.call(user: reviewer))
        expect(conversation.reviewed_at).to be_present
      end
      us_company.ai_chat_conversations.triage_status_unreviewed.find_each do |conversation|
        expect(conversation.reviewed_by).to be_nil
        expect(conversation.reviewed_at).to be_nil
      end
    end

    it "unions labels per conversation and cycles notes from the last row" do
      described_class.create_samples!(companies: [ us_company ], reviewers: [ reviewer ])

      expect(us_company.ai_chat_conversations.where("labels @> ?::jsonb", [ "docs-gap" ].to_json).count).to eq(4)
      expect(us_company.ai_chat_conversations.where.not(notes: nil).count).to eq(3)
    end

    it "repeats content so duplicated questions share a fingerprint" do
      described_class.create_samples!(companies: [ us_company ], reviewers: [ reviewer ])

      fingerprints = us_company.ai_chat_messages.group(:content_fingerprint).count.values
      expect(fingerprints.max).to eq(2)
    end

    it "spreads dates deterministically with rows inside and outside the 7-day window" do
      described_class.create_samples!(companies: [ us_company ], reviewers: [ reviewer ])

      expect(us_company.ai_chat_messages.where(created_at: 7.days.ago..).count).to eq(2)
      expect(us_company.ai_chat_messages.minimum(:created_at)).to be < 30.days.ago
      expect(us_company.ai_chat_messages.maximum(:created_at)).to be <= Time.current
    end

    it "groups rows into conversations" do
      described_class.create_samples!(companies: [ us_company ], reviewers: [ reviewer ])

      sizes = us_company.ai_chat_conversations.map { |conversation| conversation.ai_chat_messages.count }
      expect(sizes.sort).to eq([ 2, 2, 2, 2, 2 ])
      expect(us_company.ai_chat_conversations.count).to eq(5)
    end

    it "writes the capture metadata shape and role" do
      described_class.create_samples!(companies: [ us_company ], reviewers: [ reviewer ])

      us_company.ai_chat_messages.find_each do |message|
        expect(message.metadata["model"]).to eq(Ai::Chat::Config::MODEL)
        expect(message.role).to eq("user")
      end
    end

    it "falls back to the owner when the company has no other employees" do
      described_class.create_samples!(companies: [ owner_only_company ], reviewers: [ reviewer ])

      owner = owner_only_company.employees.find_by!(business_type: :owner)
      expect(owner_only_company.ai_chat_messages.where(employee: nil)).to be_empty
      expect(owner_only_company.ai_chat_messages.distinct.pluck(:employee_id)).to eq([ owner.id ])
    end
  end
end
