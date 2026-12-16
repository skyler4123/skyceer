require 'rails_helper'

# The change-email feature is intentionally disabled: Identity::EmailsController
# redirects every action to the homepage (routes/templates kept for reopening).
# Pair: GET redirects away; PATCH changes nothing and sends no mail.
RSpec.describe Identity::EmailsController, type: :request do
  let(:user) do
    create(:user,
           email: "keep-this@example.com",
           password: "Password@1234",
           password_confirmation: "Password@1234",
           verified: true)
  end

  before do
    ActionMailer::Base.deliveries.clear
    get sign_in_for_test_path(email: user.email)
  end

  it "redirects GET edit to the homepage" do
    get edit_identity_email_path

    expect(response).to redirect_to(root_path)
  end

  it "does not change the email (or send mail) on PATCH update" do
    # Forgery protection is on for this HTML controller (see test.rb), and it
    # runs before the redirect guard — so present a real token, like a browser.
    # (From the homepage: signed-in users are redirected away from /sign_in.)
    get root_path
    authenticity_token = response.body[/<meta name="csrf-token" content="([^"]+)"/, 1]

    patch identity_email_path, params: {
      authenticity_token: authenticity_token,
      email: "changed@example.com",
      password_challenge: "Password@1234"
    }

    expect(response).to redirect_to(root_path)
    expect(user.reload.email).to eq("keep-this@example.com")
    expect(user.verified).to be(true)
    expect(ActionMailer::Base.deliveries).to be_empty
  end
end
