# frozen_string_literal: true

require "rails_helper"

RSpec.describe SystemReferral, type: :model do
  it "generates a REF- code on create" do
    referral = create(:system_referral)
    expect(referral.code).to match(/\AREF-[A-Z0-9]{8}\z/)
    expect(referral.available_credits).to eq(0)
    expect(referral.earned_credits).to eq(0)
  end

  it "normalizes a manually assigned code" do
    referral = create(:system_referral, code: " ref-ab12cd34 ")
    expect(referral.code).to eq("REF-AB12CD34")
  end

  it "is invalid with a duplicate user" do
    referral = create(:system_referral)
    duplicate = build(:system_referral, user: referral.user)
    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:user_id]).to be_present
  end

  it "is invalid with a duplicate code" do
    referral = create(:system_referral)
    duplicate = build(:system_referral, code: referral.code)
    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:code]).to be_present
  end

  it "is invalid with negative pool balances" do
    referral = build(:system_referral, available_credits: -1)
    expect(referral).not_to be_valid
    expect(referral.errors[:available_credits]).to be_present
  end
end

RSpec.describe SystemReferralAppointment, type: :model do
  it "is valid for distinct referrer and referred users" do
    expect(build(:system_referral_appointment)).to be_valid
  end

  it "is invalid when referrer and referred are the same user" do
    user = create(:user, :company_owner)
    appointment = build(:system_referral_appointment,
      system_referral: create(:system_referral, user: user),
      referrer_user: user, referred_user: user)
    expect(appointment).not_to be_valid
    expect(appointment.errors[:referred_user]).to be_present
  end

  it "is invalid when the referred user already has an appointment" do
    appointment = create(:system_referral_appointment)
    duplicate = build(:system_referral_appointment, referred_user: appointment.referred_user)
    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:referred_user_id]).to be_present
  end

  it "is invalid with non-positive credit snapshots" do
    appointment = build(:system_referral_appointment, referrer_credits: 0)
    expect(appointment).not_to be_valid
    expect(appointment.errors[:referrer_credits]).to be_present
  end
end

RSpec.describe SystemReferralAllocation, type: :model do
  it "is valid for a company owned by the referral user" do
    expect(build(:system_referral_allocation)).to be_valid
  end

  it "is invalid for a company owned by someone else" do
    allocation = build(:system_referral_allocation, company: create(:company))
    expect(allocation).not_to be_valid
    expect(allocation.errors[:company]).to be_present
  end

  it "is invalid with non-positive credits" do
    allocation = build(:system_referral_allocation, credits: 0)
    expect(allocation).not_to be_valid
    expect(allocation.errors[:credits]).to be_present
  end
end
