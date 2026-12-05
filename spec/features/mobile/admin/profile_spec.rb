# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Mobile admin profile", type: :feature, js: true do
  let(:admin) { create(:user, :admin) }

  before { sign_in(admin) }

  scenario "shows the signed-in staff account" do
    visit mobile_admin_profile_path

    expect(page).to have_content("Profile", wait: 10)
    expect(page).to have_content(admin.email)
    expect(page).to have_content(admin.username)
    expect(page).to have_content("Administrator")
    expect(page).to have_content("Profile editing is available on desktop.")
  end

  scenario "signs out and returns to the employee sign-in" do
    visit mobile_admin_profile_path
    expect(page).to have_button("Sign Out", wait: 10)

    click_button "Sign Out"

    expect(page).to have_current_path(mobile_sign_in_path, wait: 10)
    expect(page).to have_content("Signed out")
  end
end
