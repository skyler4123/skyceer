# frozen_string_literal: true

require "rails_helper"

RSpec.describe SystemReferrals::GrantService, type: :service do
  let(:appointment) { create(:system_referral_appointment) }
  let(:referrer_pool) { appointment.system_referral }

  it "does not grant while the referred user is not an owner with a company" do
    referred = create(:user)
    pending = create(:system_referral_appointment, referred_user: referred)

    expect(described_class.call(appointment: pending)).to eq(false)
    expect(pending.reload.granted_at).to be_nil
    expect(pending.system_referral.reload.available_credits).to eq(0)
  end

  it "credits both pools once the referred user owns a company" do
    create(:company, user: appointment.referred_user)

    expect(described_class.call(appointment: appointment)).to eq(true)

    appointment.reload
    expect(appointment.granted_at).to be_present
    expect(referrer_pool.reload.available_credits).to eq(SYSTEM_REFERRAL_REFERRER_CREDITS)
    expect(referrer_pool.earned_credits).to eq(SYSTEM_REFERRAL_REFERRER_CREDITS)
    referred_pool = SystemReferral.find_by(user: appointment.referred_user)
    expect(referred_pool.available_credits).to eq(SYSTEM_REFERRAL_REFERRED_CREDITS)
    expect(referred_pool.earned_credits).to eq(SYSTEM_REFERRAL_REFERRED_CREDITS)
  end

  it "is idempotent: a second grant changes nothing" do
    create(:company, user: appointment.referred_user)
    described_class.call(appointment: appointment)

    expect(described_class.call(appointment: appointment.reload)).to eq(false)
    expect(referrer_pool.reload.available_credits).to eq(SYSTEM_REFERRAL_REFERRER_CREDITS)
  end

  it "does not grant an already granted appointment" do
    granted = create(:system_referral_appointment, granted_at: Time.current)
    create(:company, user: granted.referred_user)

    expect(described_class.call(appointment: granted)).to eq(false)
    expect(granted.system_referral.reload.available_credits).to eq(0)
  end
end

RSpec.describe SystemReferrals::AllocateService, type: :service do
  let(:referral) { create(:system_referral, :with_pool) }
  let(:company) { create(:company, user: referral.user) }

  it "moves credits from the pool into the company promo wallet" do
    before = company.company_wallet.reload.promo_credit_balance

    result = described_class.call(user: referral.user, company: company, amount: 400)

    expect(result[:success]).to eq(true)
    expect(referral.reload.available_credits).to eq(600)
    expect(result[:allocation].company).to eq(company)
    expect(result[:allocation].credits).to eq(400)
    expect(company.company_wallet.reload.promo_credit_balance).to eq(before + 400)
    log = CompanyWalletLog.where(source: result[:allocation]).order(:created_at).last
    expect(log).to be_present
    expect(log.balance_type_promo?).to eq(true)
    expect(log.change_amount).to eq(400)
  end

  it "allows repeated partial allocations until the pool is empty" do
    described_class.call(user: referral.user, company: company, amount: 600)
    result = described_class.call(user: referral.user, company: company, amount: 400)

    expect(result[:success]).to eq(true)
    expect(referral.reload.available_credits).to eq(0)
  end

  it "fails when the amount exceeds the pool and changes nothing" do
    before = company.company_wallet.reload.promo_credit_balance

    result = described_class.call(user: referral.user, company: company, amount: 1_001)

    expect(result[:success]).to eq(false)
    expect(result[:errors]).to be_present
    expect(referral.reload.available_credits).to eq(1_000)
    expect(company.company_wallet.reload.promo_credit_balance).to eq(before)
  end

  it "fails for a company owned by another user" do
    other_company = create(:company)
    result = described_class.call(user: referral.user, company: other_company, amount: 100)

    expect(result[:success]).to eq(false)
    expect(referral.reload.available_credits).to eq(1_000)
  end

  it "fails for a non-positive amount" do
    result = described_class.call(user: referral.user, company: company, amount: 0)
    expect(result[:success]).to eq(false)
    expect(referral.reload.available_credits).to eq(1_000)
  end
end

RSpec.describe SystemReferrals::DailyGrantJob, type: :job do
  it "grants eligible appointments and skips ineligible ones" do
    eligible = create(:system_referral_appointment)
    create(:company, user: eligible.referred_user)
    ineligible_referred = create(:user)
    ineligible = create(:system_referral_appointment, referred_user: ineligible_referred)

    described_class.perform_now

    expect(eligible.reload.granted_at).to be_present
    expect(ineligible.reload.granted_at).to be_nil
  end

  it "continues granting other appointments when one row raises" do
    bad = create(:system_referral_appointment)
    good = create(:system_referral_appointment)
    create(:company, user: bad.referred_user)
    create(:company, user: good.referred_user)

    allow(SystemReferrals::GrantService).to receive(:call).and_wrap_original do |original, appointment:|
      raise StandardError, "boom" if appointment.id == bad.id

      original.call(appointment: appointment)
    end

    expect { described_class.perform_now }.not_to raise_error
    expect(good.reload.granted_at).to be_present
    expect(bad.reload.granted_at).to be_nil
  end

  it "is safe to run twice" do
    appointment = create(:system_referral_appointment)
    create(:company, user: appointment.referred_user)

    described_class.perform_now
    described_class.perform_now

    expect(appointment.system_referral.reload.available_credits)
      .to eq(SYSTEM_REFERRAL_REFERRER_CREDITS)
  end
end
