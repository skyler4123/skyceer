# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Mobile admin sign-in", type: :feature, js: true do
  scenario "opens the staff form from the employee sign-in page" do
    visit mobile_sign_in_path

    click_link "Sign in as platform staff"

    expect(page).to have_current_path(mobile_admin_sign_in_path, wait: 10)
    expect(page).to have_content("Sign in to the support console", wait: 10)
    expect(page).to have_content("Platform staff")
  end

  scenario "rejects an employee account on the staff form" do
    employee = create(:user)

    visit mobile_admin_sign_in_path
    fill_in "Email", with: employee.email
    fill_in "Password", with: "Password@1234"
    click_button "Sign In"

    expect(page).to have_content("does not have platform staff access", wait: 10)
    expect(page).to have_field("Email", with: employee.email)
  end

  scenario "shows the no-employee error on the employee form" do
    admin = create(:user, :admin)

    visit mobile_sign_in_path
    fill_in "Email", with: admin.email
    fill_in "Password", with: "Password@1234"
    click_button "Sign In"

    expect(page).to have_content("No employee profile is linked to this account.", wait: 10)
    expect(page).to have_field("Email", with: admin.email)
  end
end
