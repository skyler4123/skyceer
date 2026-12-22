# frozen_string_literal: true

require "rails_helper"

RSpec.feature "System referral Google sign-up capture", type: :feature, js: true do
  let(:referral) { create(:system_referral) }
  let(:google_email) { "gref-#{SecureRandom.hex(6)}@example.com" }

  before do
    OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new({
      provider: "google_oauth2",
      uid: "google-ref-#{SecureRandom.hex(8)}",
      info: { email: google_email, name: "Google Ref" }
    })
  end

  after do
    OmniAuth.config.mock_auth[:google_oauth2] = nil
  end

  scenario "new Google user arriving from a ref link redeems the code" do
    visit sign_up_path(ref: referral.code)
    expect(page).to have_selector("#referral-code", wait: 10)

    click_button "Sign up with Google"

    expect(page).to have_selector('[data-controller="avatar"]', wait: 10)
    user = User.find_by(email: google_email)
    expect(user).to be_present
    appointment = SystemReferralAppointment.find_by(referred_user: user)
    expect(appointment).to be_present
    expect(appointment.referrer_user).to eq(referral.user)
  end

  scenario "returning Google user with a stash cookie does not redeem" do
    returning = Seed::UserService.create(
      email: google_email, password: "Password@1234", system_role: :company_employee
    )

    visit sign_up_path(ref: referral.code)
    expect(page).to have_selector("#referral-code", wait: 10)

    click_button "Sign up with Google"

    expect(page).to have_selector('[data-controller="avatar"]', wait: 10)
    expect(SystemReferralAppointment.where(referred_user: returning)).not_to exist
  end

  scenario "new Google user without a ref link creates no appointment" do
    visit sign_up_path
    expect(page).to have_selector("#referral-code", wait: 10)

    click_button "Sign up with Google"

    expect(page).to have_selector('[data-controller="avatar"]', wait: 10)
    user = User.find_by(email: google_email)
    expect(SystemReferralAppointment.where(referred_user: user)).not_to exist
  end
end
