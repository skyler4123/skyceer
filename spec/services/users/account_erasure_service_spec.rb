# frozen_string_literal: true

require "rails_helper"

RSpec.describe Users::AccountErasureService do
  let!(:company) { create(:company) }
  let!(:user) { create(:user) }
  let!(:employee) { create(:employee, company: company, user: user, name: "Normal User") }
  let!(:customer) { create(:customer, company: company, user: user) }
  let!(:payroll) { create(:payroll, company: company, employee: employee) }
  let!(:appointment) do
    CustomerUserAppointment.create!(company: company, customer: customer, user: user)
  end
  let!(:mfa_method) { UserMfaMethod.create!(user: user, method: :totp, secret: "x") }

  before do
    ConsentRecord.record_signup_acceptances!(user, locale: "en", source: "spec")
  end

  def schedule_user!
    described_class.schedule(user: user)
  end

  describe ".schedule success path" do
    it "creates a pending purge, destroys sessions, and keeps the user and person links intact", :active_job do
      user.sessions.create!(single_access_token: SecureRandom.hex(20))
      user.sign_in_tokens.create!

      purge = nil
      expect {
        expect { purge = schedule_user! }.to have_enqueued_mail(UserMailer, :account_deletion_scheduled)
      }.to change(PurgeUser, :count).by(1).and change(Session.where(user_id: user.id), :count).by(-1)

      expect(purge.status_pending?).to be(true)
      expect(purge.user).to eq(user)
      expect(purge.grace_period_days).to eq(ACCOUNT_DELETION_GRACE_DAYS)
      expect(purge.purge_at).to be_within(1.second).of(purge.requested_at + ACCOUNT_DELETION_GRACE_DAYS.days)
      expect(purge.metadata["company_ids"]).to include(company.id)

      expect(user.reload).to be_present
      expect(employee.reload.user).to eq(user)
      expect(customer.reload.user).to eq(user)
      expect(UserMfaMethod.where(user_id: user.id)).to be_present
      expect(user.sign_in_tokens.reload).to be_empty
      expect(DataSubjectRequest.where(user_id: user.id)).to be_empty
    end

    it "refuses to schedule twice" do
      schedule_user!

      expect { schedule_user! }.to raise_error(Users::AccountErasureService::Error, /already scheduled/)
      expect(PurgeUser.where(user_id: user.id).count).to eq(1)
    end
  end

  describe ".restore" do
    it "cancels the pending purge and keeps the account" do
      purge = schedule_user!

      described_class.restore(purge_user: purge)

      expect(purge.reload.status_cancelled?).to be(true)
      expect(purge.cancelled_at).to be_present
      expect(user.reload).to be_present
      expect(employee.reload.user).to eq(user)
    end

    it "fails when the purge is no longer pending" do
      purge = schedule_user!
      purge.update!(status: :cancelled)

      expect { described_class.restore(purge_user: purge) }
        .to raise_error(Users::AccountErasureService::Error)
      expect(user.reload).to be_present
    end

    it "fails after the deadline has passed" do
      purge = schedule_user!
      purge.update!(purge_at: 1.hour.ago)

      expect { described_class.restore(purge_user: purge) }
        .to raise_error(Users::AccountErasureService::Error)
    end
  end

  describe ".purge success path" do
    it "erases only the User, unlinks person records, and keeps company data and proof rows" do
      ticket = CompanyTicket.create!(company: company, employee: employee, name: "Help")
      CompanyTicketComment.create_for!(ticket: ticket, employee: employee, message: "hi")
      purge = schedule_user!

      expect {
        described_class.purge(purge_user: purge)
      }.to change(User, :count).by(-1)

      expect(User.where(id: user.id)).to be_empty
      expect(employee.reload.user).to be_nil
      expect(employee.payrolls).to include(payroll)
      expect(customer.reload.user).to be_nil
      expect(CustomerUserAppointment.where(user_id: user.id)).to be_empty
      expect(UserMfaMethod.where(user_id: user.id)).to be_empty
      expect(CompanyTicketComment.count).to eq(1)

      expect(ConsentRecord.where(user_id: user.id).count).to eq(2)

      receipt = DataSubjectRequest.where(user_id: user.id).sole
      expect(receipt.request_type_erasure?).to be(true)
      expect(receipt.status_completed?).to be(true)
      expect(receipt.completed_at).to be_present
      expect(receipt.metadata["company_ids"]).to include(company.id)

      expect(purge.reload.status_completed?).to be(true)
      expect(purge.completed_at).to be_present
    end

    it "scrubs system referral rows and appointments on both sides" do
      other_referral = create(:system_referral)
      create(:system_referral_appointment, referred_user: user, system_referral: other_referral,
        referrer_user: other_referral.user)
      own_referral = create(:system_referral, user: user)
      create(:system_referral_appointment, system_referral: own_referral, referrer_user: user)

      purge = schedule_user!
      described_class.purge(purge_user: purge)

      expect(SystemReferral.where(user_id: user.id)).to be_empty
      expect(SystemReferralAppointment.where(referred_user_id: user.id)).to be_empty
      expect(SystemReferralAppointment.where(referrer_user_id: user.id)).to be_empty
      # The other user's own referral row survives.
      expect(SystemReferral.where(id: other_referral.id)).to exist
    end

    it "completes idempotently when the user is already gone" do
      purge = schedule_user!
      # Simulate a prior partial cleanup: scrub credential links, unlink
      # person records, then remove the user row itself.
      UserMfaMethod.where(user_id: user.id).destroy_all
      CustomerUserAppointment.where(user_id: user.id).destroy_all
      employee.update!(user: nil)
      customer.update!(user: nil)
      user.destroy!

      expect { described_class.purge(purge_user: purge) }.not_to raise_error
      expect(purge.reload.status_completed?).to be(true)
    end
  end

  describe ".purge failure paths (no side effects)" do
    it "refuses when the user became ineligible after scheduling" do
      purge = schedule_user!
      create(:company_order, user: user)

      expect { described_class.purge(purge_user: purge) }
        .to raise_error(Users::AccountErasureService::Error, /orders/)

      expect(user.reload).to be_present
      expect(employee.reload.user).to eq(user)
      expect(purge.reload.status_pending?).to be(true)
    end

    it "refuses a purge that is no longer active" do
      purge = schedule_user!
      purge.update!(status: :cancelled)

      expect { described_class.purge(purge_user: purge) }
        .to raise_error(Users::AccountErasureService::Error)
      expect(user.reload).to be_present
    end
  end

  describe ".schedule failure paths (no side effects)" do
    it "refuses a company owner" do
      owner = company.user

      expect(described_class.eligibility(user: owner)).to eq({ eligible: false, reason: :company_owner })
      expect {
        described_class.schedule(user: owner)
      }.to raise_error(Users::AccountErasureService::Error, /owner/)

      expect(owner.reload).to be_present
      expect(company.employees.find_by(business_type: "owner").user).to eq(owner)
      expect(PurgeUser.where(user_id: owner.id)).to be_empty
    end

    it "refuses platform staff" do
      staff = create(:user, :admin)

      expect(described_class.eligibility(user: staff)).to eq({ eligible: false, reason: :platform_staff })
      expect {
        described_class.schedule(user: staff)
      }.to raise_error(Users::AccountErasureService::Error, /staff/)

      expect(staff.reload).to be_present
      expect(PurgeUser.where(user_id: staff.id)).to be_empty
    end

    it "refuses a user with company orders" do
      create(:company_order, user: user)

      expect(described_class.eligibility(user: user)).to eq({ eligible: false, reason: :company_orders })
      expect {
        schedule_user!
      }.to raise_error(Users::AccountErasureService::Error, /orders/)

      expect(user.reload).to be_present
      expect(employee.reload.user).to eq(user)
      expect(PurgeUser.where(user_id: user.id)).to be_empty
    end

    it "refuses a user who manages child logins" do
      create(:user, parent_user: user)

      expect(described_class.eligibility(user: user)).to eq({ eligible: false, reason: :child_users })
      expect {
        schedule_user!
      }.to raise_error(Users::AccountErasureService::Error, /logins/)

      expect(user.reload).to be_present
      expect(PurgeUser.where(user_id: user.id)).to be_empty
    end
  end

  describe ".eligibility" do
    it "reports eligibility for a normal user" do
      result = described_class.eligibility(user: user)

      expect(result[:eligible]).to be(true)
      expect(result[:reason]).to be_nil
    end
  end
end
