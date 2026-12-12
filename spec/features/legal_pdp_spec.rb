require 'rails_helper'

RSpec.feature "Legal policy and consent (PDP)", type: :feature, js: true do
  def accept_required_policies
    find('#terms-accepted', wait: 10).set(true)
    find('#privacy-accepted', wait: 10).set(true)
  end

  def fill_sign_up_form
    within 'form[role="sign-up-form"]', wait: 10 do
      fill_in "Email", with: "legal-signup@example.com"
      fill_in "Password", with: "Password@1234"
      fill_in "Password confirmation", with: "Password@1234"
    end
  end

  scenario "privacy policy page renders the current version and summary" do
    visit privacy_path

    expect(page).to have_content("Privacy Policy", wait: 10)
    expect(page).to have_content(PRIVACY_POLICY_VERSION)
    expect(page).to have_content(/What we collect|We collect/i)
    expect(page).to have_link("Terms of Service", href: terms_path)
    expect(page).to have_css(".legal-doc h2", text: "What we collect")
    expect(page).to have_css(".legal-doc blockquote")
    expect(page).not_to have_content("## What we collect")
  end

  scenario "terms page renders in Vietnamese when the language is vi" do
    visit root_path
    page.execute_script("localStorage.setItem('languageCode', 'vi')")
    page.execute_script("document.cookie = 'language_code=vi; path=/'")

    visit terms_path

    expect(page).to have_content(/Điều khoản dịch vụ/, wait: 10)
    expect(page).to have_content(TERMS_POLICY_VERSION)
    expect(page).to have_css(".legal-doc h2", text: "Tài khoản của bạn")
    expect(page).to have_css(".legal-doc h2", text: "Phụ lục A")
  end

  scenario "terms page states credit, subscription cancellation and data-processing annex rules" do
    visit terms_path

    expect(page).to have_content("Charges and credits", wait: 10)
    expect(page).to have_content("top-up payments and purchased credits are not refundable")
    expect(page).to have_content("does not cover usage beyond the credits granted")
    expect(page).to have_content("may turn off auto-renewal at any time in the app")
    expect(page).to have_content("does not cancel or shorten the current plan")
    expect(page).to have_content("Fees already paid for a plan period are not refunded")
    expect(page).to have_css(".legal-doc h2", text: "Annex A")
    expect(page).to have_content("your company is the data controller and Skyceer is its data processor")
  end

  scenario "sign-up policy and marketing options explain themselves with tooltips" do
    visit sign_up_path

    tooltips = page.execute_script("return Array.from(document.querySelectorAll('[data-tooltip-html-value]')).map(e => e.getAttribute('data-tooltip-html-value')).join(' | ')")
    expect(tooltips).to include("Required to create your account: your service agreement")
    expect(tooltips).to include("Required to create your account: what data Skyceer collects")
    expect(tooltips).to include("On = Skyceer may send product news")
  end

  scenario "sign-up without accepting both policies creates no user" do
    visit sign_up_path
    fill_sign_up_form

    within 'form[role="sign-up-form"]' do
      click_button "Sign Up"
    end

    expect(page).to have_current_path(sign_up_path, wait: 10)
    expect(User.find_by(email: "legal-signup@example.com")).to be_nil
  end

  scenario "sign-up with both policies records acceptance and leaves marketing ungranted by default" do
    visit sign_up_path
    fill_sign_up_form
    accept_required_policies

    within 'form[role="sign-up-form"]' do
      click_button "Sign Up"
    end

    expect(page).to have_selector('[data-controller="avatar"]', wait: 10)
    user = User.find_by(email: "legal-signup@example.com")
    expect(user.consent_records.where(policy_key: "terms_of_service", action: "accepted")).to exist
    expect(user.consent_records.where(policy_key: "privacy_policy", action: "accepted")).to exist
    expect(user.consent_records.where(policy_key: "marketing")).not_to exist
  end

  scenario "sign-up with the optional marketing box records marketing granted" do
    visit sign_up_path
    fill_sign_up_form
    accept_required_policies
    find('#marketing-consent', wait: 10).set(true)

    within 'form[role="sign-up-form"]' do
      click_button "Sign Up"
    end

    expect(page).to have_selector('[data-controller="avatar"]', wait: 10)
    user = User.find_by(email: "legal-signup@example.com")
    expect(user.consent_records.where(policy_key: "marketing", action: "granted")).to exist
  end

  scenario "existing user without current acceptances is sent to the privacy center and can accept there" do
    user = create(:user, system_role: :company_owner, password: 'Password@1234', password_confirmation: 'Password@1234')

    visit sign_in_path
    within 'form[role="sign-in-form"]', wait: 10 do
      find('input[name="email"]', wait: 5).set(user.email)
      find('input[name="password"]', wait: 5).set(user.password)
      click_button "Sign In"
    end

    expect(page).to have_current_path(privacy_center_path, wait: 10)
    accept_required_policies
    click_button "Accept policies"

    expect(page).to have_current_path(root_path, wait: 10)
    expect(page).not_to have_selector("#alert")
    expect(user.consent_records.where(policy_key: "privacy_policy", action: "accepted", policy_version: PRIVACY_POLICY_VERSION)).to exist
    expect(user.consent_records.where(policy_key: "terms_of_service", action: "accepted", policy_version: TERMS_POLICY_VERSION)).to exist
  end

  scenario "existing user who accepts only one policy stays on the privacy center and records nothing" do
    user = create(:user, system_role: :company_owner, password: 'Password@1234', password_confirmation: 'Password@1234')

    visit sign_in_path
    within 'form[role="sign-in-form"]', wait: 10 do
      find('input[name="email"]', wait: 5).set(user.email)
      find('input[name="password"]', wait: 5).set(user.password)
      click_button "Sign In"
    end

    expect(page).to have_current_path(privacy_center_path, wait: 10)
    find('#terms-accepted', wait: 10).set(true)
    click_button "Accept policies"

    expect(page).to have_current_path(privacy_center_path, wait: 10)
    expect(page).to have_content("Please accept both the Terms of Service and the Privacy Policy.", wait: 10)
    expect(user.consent_records.where(policy_key: "privacy_policy")).not_to exist
    expect(user.consent_records.where(policy_key: "terms_of_service")).not_to exist
  end

  scenario "privacy center grants and withdraws marketing consent from the saved preference" do
    user = create(:user, system_role: :company_owner, password: 'Password@1234', password_confirmation: 'Password@1234')
    ConsentRecord.record_signup_acceptances!(user, locale: "en", source: "spec")
    sign_in(user)

    visit privacy_center_path
    marketing_tooltip = find("label[data-tooltip-html-value]", wait: 10)[:"data-tooltip-html-value"]
    expect(marketing_tooltip).to include("Service emails (verification, password) always arrive")
    find('#marketing-consent', wait: 10).set(true)
    click_button "Save preferences"

    expect(page).to have_content(/saved/i, wait: 10)
    expect(user.consent_records.where(policy_key: "marketing", action: "granted")).to exist

    uncheck("marketing-consent")
    expect(find('#marketing-consent', wait: 10).checked?).to be(false)
    click_button "Save preferences"

    expect(page).to have_content(/saved/i, wait: 10)
    expect(ConsentRecord.current_for(user, "marketing").action).to eq("withdrawn")
  end
end
