require "rails_helper"

RSpec.feature "Privacy center delete account", type: :feature, js: true do
  let!(:company) { create(:company) }
  let!(:user) { create(:user, password: "Password@1234", password_confirmation: "Password@1234") }
  let!(:employee) { create(:employee, company: company, user: user, name: "Normal User") }

  scenario "normal user deletes their account from the dedicated page and company data remains" do
    sign_in(user)

    visit delete_account_privacy_center_path

    expect(page).to have_content("Delete your Skyceer account", wait: 10)
    expect(page).to have_content("What Skyceer will delete")
    expect(page).to have_content("What Skyceer will not delete")
    expect(page).to have_content(company.name)
    expect(page).to have_content("Copies of your account in search results and server cache.")
    expect(page).to have_button("Delete my account", disabled: true)

    fill_in "delete-account-email", with: "wrong@example.com"
    find("#delete-account-acknowledge", wait: 5).set(true)
    expect(page).to have_button("Delete my account", disabled: true)

    fill_in "delete-account-email", with: user.email
    expect(page).to have_button("Delete my account", disabled: false)

    click_button "Delete my account"

    expect(page).to have_current_path(sign_in_path, wait: 10)
    expect(User.where(id: user.id)).to be_empty
    expect(employee.reload.user).to be_nil
  end

  scenario "company owner sees why they cannot delete here" do
    sign_in(company.user)

    visit delete_account_privacy_center_path

    expect(page).to have_content("Company owners cannot delete their account here.", wait: 10)
    expect(page).to have_no_button("Delete my account")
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
