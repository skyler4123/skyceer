# frozen_string_literal: true

require "rails_helper"

# Full journey, both sides: B arrives through A's ref link (scenario 1) or
# pastes A's code late as an existing owner (scenario 2); B becomes/stays an
# owner, the daily grant job credits BOTH referral pools, and each owner
# allocates pool credits into their own company wallet. No credit may move
# before the job runs.
RSpec.feature "System referral full journey", type: :feature, js: true do
  let(:company_a) { create(:company) }
  let(:referrer) { company_a.user }
  let(:referral_a) { SystemReferrals::CodeService.ensure_for(referrer) }

  def unique_email
    "journey-#{SecureRandom.hex(6)}@example.com"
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

  def allocate_via_page(company:, amount:)
    form = find("form[data-company-id='#{company.id}']", wait: 10)
    within(form) do
      fill_in "allocate-amount-#{company.id}", with: amount.to_s
      click_button "Allocate"
    end
    expect(page).to have_selector(".toastify", wait: 10)
  end

  def delimited(amount)
    amount.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse
  end

  scenario "ref-link journey credits both referrer and referred, then both allocate" do
    expect(referral_a.reload.available_credits).to eq(0)

    # B signs up through A's ref link — locked code, pending only.
    email = unique_email
    visit sign_up_path(ref: referral_a.code)
    field = find("#referral-code", wait: 10)
    expect(field.value).to eq(referral_a.code)
    expect(field[:readonly]).to eq("true")
    submit_sign_up(email)

    referred = User.find_by(email: email)
    appointment = SystemReferralAppointment.find_by(referred_user: referred)
    expect(appointment).to be_present
    expect(appointment.referrer_user).to eq(referrer)
    expect(appointment.granted_at).to be_nil
    expect(referral_a.reload.available_credits).to eq(0)
    expect(SystemReferral.find_by(user: referred)&.available_credits).to be_nil.or eq(0)

    # B becomes an owner by creating their first company through the UI.
    visit new_company_path
    fill_in "company[name]", with: "Journey Biz #{SecureRandom.hex(4)}"
    select "Retail", from: "company[business_type]"
    select "United States", from: "company[country]"
    click_button "Create Company"
    expect(page).to have_current_path(%r{/companies/[^/]+/dashboards}, wait: 10)

    expect(referred.reload.system_role_company_owner?).to eq(true)
    company_b = referred.companies.sole

    # Still nothing granted before the daily job.
    expect(appointment.reload.granted_at).to be_nil
    expect(referral_a.reload.available_credits).to eq(0)

    SystemReferrals::DailyGrantJob.perform_now

    # Both sides credited into their pools with the snapshotted amounts.
    expect(appointment.reload.granted_at).to be_present
    expect(referral_a.reload.available_credits).to eq(SYSTEM_REFERRAL_REFERRER_CREDITS)
    expect(referral_a.earned_credits).to eq(SYSTEM_REFERRAL_REFERRER_CREDITS)
    referral_b = SystemReferral.find_by(user: referred)
    expect(referral_b.available_credits).to eq(SYSTEM_REFERRAL_REFERRED_CREDITS)
    expect(referral_b.earned_credits).to eq(SYSTEM_REFERRAL_REFERRED_CREDITS)

    # B sees the granted credit on their referral page and allocates part.
    promo_before_b = company_b.company_wallet.reload.promo_credit_balance
    visit system_referral_path
    expect(page).to have_content(delimited(SYSTEM_REFERRAL_REFERRED_CREDITS), wait: 10)
    expect(page).to have_content("Granted")
    allocate_via_page(company: company_b, amount: 100_000)
    expect(referral_b.reload.available_credits).to eq(SYSTEM_REFERRAL_REFERRED_CREDITS - 100_000)
    expect(company_b.company_wallet.reload.promo_credit_balance).to eq(promo_before_b + 100_000)

    # A sees the rewarded referral and allocates part to A's company.
    promo_before_a = company_a.company_wallet.reload.promo_credit_balance
    sign_in(referrer)
    visit system_referral_path
    expect(page).to have_content("People invited", wait: 10)
    expect(page).to have_content("Rewarded")
    allocate_via_page(company: company_a, amount: 50_000)
    expect(referral_a.reload.available_credits).to eq(SYSTEM_REFERRAL_REFERRER_CREDITS - 50_000)
    expect(company_a.company_wallet.reload.promo_credit_balance).to eq(promo_before_a + 50_000)

    # A second job run grants nothing twice.
    SystemReferrals::DailyGrantJob.perform_now
    expect(referral_a.reload.available_credits).to eq(SYSTEM_REFERRAL_REFERRER_CREDITS - 50_000)
    expect(referral_b.reload.available_credits).to eq(SYSTEM_REFERRAL_REFERRED_CREDITS - 100_000)
  end

  scenario "late paste by an existing owner credits both sides on the next daily run" do
    company_b = create(:company)
    referred = company_b.user

    sign_in(referred)
    visit system_referral_path
    expect(page).to have_selector("#referral-code-input", wait: 10)
    fill_in "referral-code-input", with: referral_a.code
    click_button "Use referral code"
    expect(page).to have_selector(".toastify", text: /referral code/i, wait: 10)

    appointment = SystemReferralAppointment.find_by(referred_user: referred)
    expect(appointment).to be_present
    expect(appointment.granted_at).to be_nil
    expect(referral_a.reload.available_credits).to eq(0)

    SystemReferrals::DailyGrantJob.perform_now

    expect(appointment.reload.granted_at).to be_present
    expect(referral_a.reload.available_credits).to eq(SYSTEM_REFERRAL_REFERRER_CREDITS)
    referral_b = SystemReferral.find_by(user: referred)
    expect(referral_b.available_credits).to eq(SYSTEM_REFERRAL_REFERRED_CREDITS)

    # Referred side allocates and the wallet moves by exactly that amount.
    promo_before_b = company_b.company_wallet.reload.promo_credit_balance
    visit system_referral_path
    expect(page).to have_content("Granted", wait: 10)
    allocate_via_page(company: company_b, amount: 100_000)
    expect(company_b.company_wallet.reload.promo_credit_balance).to eq(promo_before_b + 100_000)

    # Referrer side sees the rewarded referral on their page.
    sign_in(referrer)
    visit system_referral_path
    expect(page).to have_content("Rewarded", wait: 10)
    expect(referral_a.reload.available_credits).to eq(SYSTEM_REFERRAL_REFERRER_CREDITS)
  end
end
