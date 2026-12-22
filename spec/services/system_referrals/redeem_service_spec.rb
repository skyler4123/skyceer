# frozen_string_literal: true

require "rails_helper"

RSpec.describe SystemReferrals::RedeemService, type: :service do
  let(:referral) { create(:system_referral) }
  let(:referred_user) { create(:user) }

  it "creates a pending appointment with snapshotted amounts" do
    result = described_class.call(code: referral.code, referred_user: referred_user)

    expect(result[:success]).to eq(true)
    appointment = result[:appointment]
    expect(appointment.referrer_user).to eq(referral.user)
    expect(appointment.referred_user).to eq(referred_user)
    expect(appointment.system_referral).to eq(referral)
    expect(appointment.referrer_credits).to eq(SYSTEM_REFERRAL_REFERRER_CREDITS)
    expect(appointment.referred_credits).to eq(SYSTEM_REFERRAL_REFERRED_CREDITS)
    expect(appointment.granted_at).to be_nil
  end

  it "normalizes the submitted code" do
    result = described_class.call(code: referral.code.downcase, referred_user: referred_user)
    expect(result[:success]).to eq(true)
  end

  it "fails for an unknown code and creates nothing" do
    expect {
      @result = described_class.call(code: "REF-NOPE1234", referred_user: referred_user)
    }.not_to change(SystemReferralAppointment, :count)
    expect(@result[:success]).to eq(false)
    expect(@result[:errors]).to be_present
  end

  it "fails when the referred user redeems their own code" do
    expect {
      @result = described_class.call(code: referral.code, referred_user: referral.user)
    }.not_to change(SystemReferralAppointment, :count)
    expect(@result[:success]).to eq(false)
  end

  it "fails when the referred user already redeemed a code" do
    create(:system_referral_appointment, referred_user: referred_user)
    expect {
      @result = described_class.call(code: referral.code, referred_user: referred_user)
    }.not_to change(SystemReferralAppointment, :count)
    expect(@result[:success]).to eq(false)
    expect(@result[:errors]).to be_present
  end

  it "fails for a blank code" do
    result = described_class.call(code: "", referred_user: referred_user)
    expect(result[:success]).to eq(false)
    expect(result[:errors]).to be_present
  end
end
