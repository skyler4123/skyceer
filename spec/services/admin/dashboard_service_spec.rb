# frozen_string_literal: true

require "rails_helper"

RSpec.describe Admin::DashboardService do
  subject(:dashboard) { described_class.new.call }

  describe "owners" do
    it "counts company_owner users against MAX_COMPANY_OWNERS with remaining slots" do
      create(:user, :company_owner)
      create(:user, :company_owner)

      owners = dashboard[:owners]
      expect(owners[:used]).to eq(User.where(system_role: :company_owner).count)
      expect(owners[:limit]).to eq(MAX_COMPANY_OWNERS)
      expect(owners[:remaining]).to eq([ MAX_COMPANY_OWNERS - owners[:used], 0 ].max)
      expect(owners[:status]).to eq("open")
    end

    it "reports full when used reaches the limit" do
      create(:user, :company_owner)
      stub_const("MAX_COMPANY_OWNERS", User.where(system_role: :company_owner).count)
      expect(dashboard[:owners][:status]).to eq("full")
      expect(dashboard[:owners][:remaining]).to eq(0)
    end

    it "reports closed when the limit is 0" do
      create(:user, :company_owner)
      stub_const("MAX_COMPANY_OWNERS", 0)

      expect(dashboard[:owners][:status]).to eq("closed")
      expect(dashboard[:owners][:remaining]).to eq(0)
    end

    it "counts only owners created in the last 30 days as new" do
      fresh = create(:user, :company_owner)
      old = create(:user, :company_owner)
      old.update_columns(created_at: 31.days.ago)

      expect(dashboard[:owners][:new_last_30_days]).to eq(1)
      expect(fresh).to be_persisted
    end
  end

  describe "companies and users" do
    it "returns company totals with the 30-day window" do
      company = create(:company)
      company.update_columns(created_at: 31.days.ago)

      expect(dashboard[:companies][:total]).to eq(Company.count)
      expect(dashboard[:companies][:new_last_30_days]).to eq(Company.where(created_at: 30.days.ago..).count)
    end

    it "groups users by role, with platform_staff combining admin and super_admin" do
      create(:user, :admin)
      create(:user, :super_admin)
      create(:user, :company_owner)

      by_role = dashboard[:users][:by_role]
      expect(by_role[:platform_staff]).to eq(User.where(system_role: %i[admin super_admin]).count)
      expect(by_role[:company_owner]).to eq(User.where(system_role: :company_owner).count)
      expect(by_role[:company_employee]).to eq(User.where(system_role: :company_employee).count)
      expect(dashboard[:users][:total]).to eq(User.count)
    end

    it "fails soft on totals when a table is empty (zeros, not nil)" do
      expect(dashboard[:totals][:branches]).to eq(total: Branch.count, new_last_30_days: Branch.where(created_at: 30.days.ago..).count)
    end
  end

  describe "platform totals" do
    it "includes a backdated branch in total but not in new_last_30_days" do
      branch = create(:branch)
      branch.update_columns(created_at: 31.days.ago)

      branches = dashboard[:totals][:branches]
      expect(branches[:total]).to eq(Branch.count)
      expect(branches[:new_last_30_days]).to eq(Branch.where(created_at: 30.days.ago..).count)
    end

    it "exposes every agreed totals key" do
      expect(dashboard[:totals].keys).to contain_exactly(
        :branches, :departments, :employees, :customers, :suppliers,
        :products, :services, :orders, :invoices
      )
    end
  end

  describe "caching" do
    it "serves the cached payload on the second call until the key is deleted" do
      first = described_class.new.call
      create(:user, :company_owner)

      second = described_class.new.call
      expect(second[:owners][:used]).to eq(first[:owners][:used])

      Rails.sync_cache.delete(CacheKeyService.admin_dashboard)

      third = described_class.new.call
      expect(third[:owners][:used]).to eq(first[:owners][:used] + 1)
    end
  end

  describe "waiting" do
    it "counts open, unassigned, and urgent company tickets" do
      company = create(:company)
      owner_employee = company.employees.find_by(business_type: "owner")
      CompanyTicket.create!(company: company, employee: owner_employee, name: "Urgent unassigned", priority: :urgent)
      CompanyTicket.create!(company: company, employee: owner_employee, name: "Normal assigned", priority: :low, assigned_user: create(:user, :admin))
      CompanyTicket.create!(company: company, employee: owner_employee, name: "Closed one", priority: :urgent, status: :closed)

      waiting = dashboard[:waiting]
      expect(waiting[:open_tickets]).to eq(CompanyTicket.open_tickets.count)
      expect(waiting[:unassigned_tickets]).to eq(CompanyTicket.open_tickets.where(assigned_user_id: nil).count)
      expect(waiting[:urgent_tickets]).to eq(CompanyTicket.open_tickets.where(priority: :urgent).count)
    end

    it "counts unreviewed AI conversations and zero-credit companies" do
      company = create(:company)
      unreviewed = AiChatConversation.create!(company: company)
      AiChatMessage.create!(company: company, content: "How?", ai_chat_conversation: unreviewed)
      reviewing = AiChatConversation.create!(company: company, triage_status: :reviewing)
      AiChatMessage.create!(company: company, content: "Reviewed?", ai_chat_conversation: reviewing)
      AiChatConversation.create!(company: company) # empty: not counted

      wallet = company.company_wallet
      wallet.update_columns(main_credit_balance: 0, promo_credit_balance: 0, subscription_credit_balance: 0)

      expect(dashboard[:waiting][:unreviewed_ai_conversations])
        .to eq(AiChatConversation.with_ai_chat_messages.triage_status_unreviewed.count)
      expect(dashboard[:waiting][:companies_zero_credits]).to be >= 1
    end
  end
end
