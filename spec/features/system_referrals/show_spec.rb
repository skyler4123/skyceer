# frozen_string_literal: true

require "rails_helper"

RSpec.feature "System referral page", type: :feature, js: true do
  let(:company) { create(:company) }
  let(:owner) { company.user }

  before { sign_in(owner) }

  scenario "owner sees their code, share link, and stats" do
    other_referral = create(:system_referral, user: create(:user, :company_owner))
    create(:system_referral_appointment,
      system_referral: SystemReferrals::CodeService.ensure_for(owner))
    create(:system_referral_appointment, system_referral: other_referral)

    visit system_referral_path

    code = SystemReferral.find_by(user: owner).code
    expect(page).to have_selector("h1", text: "Referral", wait: 10)
    expect(page).to have_content(code)
    expect(page).to have_content("sign_up?ref=#{code}")
    expect(page).to have_content("People invited")
    expect(page).to have_content("Pending")
  end

  scenario "copy invite link button copies only the URL" do
    visit system_referral_path

    expect(page).to have_selector("h1", text: "Referral", wait: 10)
    code = SystemReferral.find_by(user: owner).code
    expect(page).to have_selector("button[data-copy-text$='sign_up?ref=#{code}']", wait: 10)
    copied = page.evaluate_script(
      "document.querySelector(\"button[data-copy-text$='sign_up?ref=#{code}']\")?.dataset.copyText"
    )
    expect(copied).to end_with("/sign_up?ref=#{code}")
    expect(copied).not_to include(" ")
    expect(page).to have_no_content("Join me on")
  end

  scenario "owner pastes a valid code and it becomes pending" do
    other = create(:system_referral)

    visit system_referral_path
    expect(page).to have_selector("#referral-code-input", wait: 10)
    fill_in "referral-code-input", with: other.code
    click_button "Use referral code"

    expect(page).to have_selector(".toastify", text: /referral code/i, wait: 10)
    appointment = SystemReferralAppointment.find_by(referred_user: owner)
    expect(appointment).to be_present
    expect(appointment.granted_at).to be_nil
  end

  scenario "owner pastes an invalid code and stays on the page with an error" do
    visit system_referral_path
    expect(page).to have_selector("#referral-code-input", wait: 10)
    fill_in "referral-code-input", with: "REF-BOGUS123"
    click_button "Use referral code"

    expect(page).to have_selector(".toastify", wait: 10)
    expect(page).to have_current_path(system_referral_path)
    expect(SystemReferralAppointment.where(referred_user: owner)).not_to exist
  end

  scenario "owner allocates pool credits into their company" do
    referral = create(:system_referral, :with_pool, user: owner)
    before = company.company_wallet.reload.promo_credit_balance

    visit system_referral_path
    expect(page).to have_selector("#allocate-amount-#{company.id}", wait: 10)
    fill_in "allocate-amount-#{company.id}", with: "400"
    click_button "Allocate", match: :first

    expect(page).to have_selector(".toastify", wait: 10)
    expect(referral.reload.available_credits).to eq(600)
    expect(company.company_wallet.reload.promo_credit_balance).to eq(before + 400)
  end

  scenario "owner pastes their own code and gets an error" do
    visit system_referral_path
    expect(page).to have_selector("#referral-code-input", wait: 10)
    own_code = SystemReferral.find_by(user: owner).code
    fill_in "referral-code-input", with: own_code
    click_button "Use referral code"

    expect(page).to have_selector(".toastify", text: "own referral code", wait: 10)
    expect(page).to have_current_path(system_referral_path)
    expect(SystemReferralAppointment.where(referred_user: owner)).not_to exist
  end

  scenario "already redeemed owner sees their redemption instead of the paste box" do
    other_referral = create(:system_referral)
    create(:system_referral_appointment,
      system_referral: other_referral, referrer_user: other_referral.user, referred_user: owner)

    visit system_referral_path

    expect(page).to have_content("You joined with a referral code", wait: 10)
    expect(page).to have_no_selector("#referral-code-input")
  end

  scenario "allocating more than the pool fails in the UI and changes nothing" do
    referral = create(:system_referral, :with_pool, user: owner)
    before = company.company_wallet.reload.promo_credit_balance

    visit system_referral_path
    expect(page).to have_selector("#allocate-amount-#{company.id}", wait: 10)
    fill_in "allocate-amount-#{company.id}", with: "1001"
    click_button "Allocate", match: :first

    expect(page).to have_selector(".toastify", text: "exceeds your available", wait: 10)
    expect(referral.reload.available_credits).to eq(1_000)
    expect(company.company_wallet.reload.promo_credit_balance).to eq(before)
  end

  scenario "allocating zero fails in the UI and changes nothing" do
    referral = create(:system_referral, :with_pool, user: owner)
    before = company.company_wallet.reload.promo_credit_balance

    visit system_referral_path
    expect(page).to have_selector("#allocate-amount-#{company.id}", wait: 10)
    fill_in "allocate-amount-#{company.id}", with: "0"
    click_button "Allocate", match: :first

    expect(page).to have_selector(".toastify", text: "greater than zero", wait: 10)
    expect(referral.reload.available_credits).to eq(1_000)
    expect(company.company_wallet.reload.promo_credit_balance).to eq(before)
  end

  scenario "non-owner employee cannot open the page" do
    employee_user = create(:user)
    sign_in(employee_user)

    visit system_referral_path

    expect(page).to have_current_path(root_path, wait: 10)
  end
end
