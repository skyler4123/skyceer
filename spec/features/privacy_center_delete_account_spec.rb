require "rails_helper"

RSpec.feature "Privacy center delete account", type: :feature, js: true do
  let!(:company) { create(:company) }
  let!(:user) { create(:user, password: "Password@1234", password_confirmation: "Password@1234") }
  let!(:employee) { create(:employee, company: company, user: user, name: "Normal User") }

  scenario "normal user schedules account deletion from the dedicated page and the account stays recoverable" do
    sign_in(user)

    visit delete_account_privacy_center_path

    expect(page).to have_content("Delete your Skyceer account", wait: 10)
    expect(page).to have_content("What Skyceer will delete")
    expect(page).to have_content("What Skyceer will not delete")
    expect(page).to have_content(company.name)
    expect(page).to have_content("Copies of your account in search results and server cache.")
    expect(page).to have_content("restore link")
    expect(page).to have_button("Schedule account deletion", disabled: true)

    fill_in "delete-account-email", with: "wrong@example.com"
    find("#delete-account-acknowledge", wait: 5).set(true)
    expect(page).to have_button("Schedule account deletion", disabled: true)

    fill_in "delete-account-email", with: user.email
    expect(page).to have_button("Schedule account deletion", disabled: false)

    click_button "Schedule account deletion"

    expect(page).to have_current_path(sign_in_path, wait: 10)
    expect(user.reload).to be_present
    expect(employee.reload.user).to eq(user)
    expect(PurgeUser.where(user_id: user.id, status: :pending).count).to eq(1)
  end

  scenario "scheduled user cannot sign in until they restore via the emailed link" do
    purge = Users::AccountErasureService.schedule(user: user)
    token = purge.generate_token_for(:account_restore)

    visit sign_in_path
    fill_in "Email", with: user.email
    fill_in "Password", with: "Password@1234"
    click_button "Sign In"

    expect(page).to have_content("scheduled for deletion", wait: 10)
    expect(page).to have_current_path(sign_in_path)

    visit restore_account_privacy_center_path(token: token)

    expect(page).to have_content("Restore your Skyceer account", wait: 10)
    expect(page).to have_button("Restore my account")

    click_button "Restore my account"

    expect(page).to have_current_path(sign_in_path, wait: 10)
    expect(purge.reload.status_cancelled?).to be(true)

    fill_in "Email", with: user.email
    fill_in "Password", with: "Password@1234"
    click_button "Sign In"

    expect(page).not_to have_current_path(sign_in_path, wait: 10)
  end

  scenario "invalid restore link shows an explanation and no restore button" do
    visit restore_account_privacy_center_path(token: "not-a-token")

    expect(page).to have_content("This restore link is no longer valid", wait: 10)
    expect(page).to have_no_button("Restore my account")
  end

  scenario "company owner sees why they cannot delete here" do
    sign_in(company.user)

    visit delete_account_privacy_center_path

    expect(page).to have_content("Company owners cannot delete their account here.", wait: 10)
    expect(page).to have_no_button("Schedule account deletion")
    expect(company.user.reload).to be_present
  end

  scenario "page renders in Vietnamese when the language is vi" do
    sign_in(user)
    page.execute_script("localStorage.setItem('languageCode', 'vi')")
    page.execute_script("document.cookie = 'language_code=vi; path=/'")

    visit delete_account_privacy_center_path

    expect(page).to have_content("Xóa tài khoản Skyceer của bạn", wait: 10)
    expect(page).to have_content("Skyceer sẽ xóa những gì")
  end
end
