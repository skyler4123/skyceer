# frozen_string_literal: true

require "rails_helper"

RSpec.feature "System referral sign-up capture", type: :feature, js: true do
  let(:referral) { create(:system_referral) }

  def unique_email
    "ref-#{SecureRandom.hex(6)}@example.com"
  end

  def submit_sign_up(email)
    form = find('form[role="sign-up-form"]', wait: 10)
    within(form) do
      fill_in "Email", with: email
      fill_in "Password", with: "Password@1234"
      fill_in "Password confirmation", with: "Password@1234"
      find("#terms-accepted").set(true)
      find("#privacy-accepted").set(true)
      click_button "Sign Up"
    end
    expect(page).to have_selector('[data-controller="avatar"]', wait: 10)
  end

  scenario "ref link locks the code field and redeems on sign-up" do
    email = unique_email
    visit sign_up_path(ref: referral.code)

    field = find("#referral-code", wait: 10)
    expect(field.value).to eq(referral.code)
    expect(field[:readonly]).to eq("true")

    submit_sign_up(email)

    user = User.find_by(email: email)
    appointment = SystemReferralAppointment.find_by(referred_user: user)
    expect(appointment).to be_present
    expect(appointment.referrer_user).to eq(referral.user)
    expect(appointment.granted_at).to be_nil
    expect(referral.reload.available_credits).to eq(0)
  end

  scenario "removing ref from the URL frees the sign-up from referral" do
    email = unique_email
    visit sign_up_path(ref: referral.code)
    expect(page).to have_selector("#referral-code[readonly]", wait: 10)

    visit sign_up_path
    field = find("#referral-code", wait: 10)
    expect(field.value).to be_blank
    expect(field[:readonly]).not_to eq("true")

    submit_sign_up(email)

    user = User.find_by(email: email)
    expect(SystemReferralAppointment.where(referred_user: user)).not_to exist
  end

  scenario "signing up without any code creates no appointment" do
    email = unique_email
    visit sign_up_path

    submit_sign_up(email)

    user = User.find_by(email: email)
    expect(SystemReferralAppointment.where(referred_user: user)).not_to exist
  end

  scenario "an unknown ref code never blocks sign-up" do
    email = unique_email
    visit sign_up_path(ref: "REF-BOGUS123")

    submit_sign_up(email)

    user = User.find_by(email: email)
    expect(user).to be_present
    expect(SystemReferralAppointment.where(referred_user: user)).not_to exist
  end

  scenario "typing a code into the optional field redeems it" do
    email = unique_email
    visit sign_up_path
    field = find("#referral-code", wait: 10)
    field.set(referral.code)

    submit_sign_up(email)

    user = User.find_by(email: email)
    expect(SystemReferralAppointment.find_by(referred_user: user)).to be_present
  end
end
