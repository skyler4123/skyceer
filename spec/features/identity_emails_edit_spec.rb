require 'rails_helper'

RSpec.feature "Identity email edit page (disabled)", type: :feature, js: true do
  # The change-email page is intentionally disabled (orphaned scaffold, no UI
  # entry point): every action redirects to the homepage. Routes and
  # templates are kept so the feature can be reopened by removing the guard
  # in Identity::EmailsController. Email verification stays active.
  scenario "verified user is redirected from the change-email page to the homepage" do
    user = create(:user, email: "change-email@example.com", verified: true)

    visit sign_in_for_test_path(email: user.email)
    visit edit_identity_email_path

    expect(page).to have_current_path(root_path, wait: 10)
    expect(page).not_to have_content("Change your email")
  end

  scenario "unverified user is redirected from the verify-email page to the homepage" do
    user = create(:user, email: "verify-email@example.com", verified: false)

    visit sign_in_for_test_path(email: user.email)
    visit edit_identity_email_path

    expect(page).to have_current_path(root_path, wait: 10)
    expect(page).not_to have_content("Verify your email")
    expect(page).not_to have_button("Re-send verification email")
  end
end
