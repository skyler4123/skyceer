# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Passwordless sign-in while scheduled for deletion", type: :request do
  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
  ensure
    ActionController::Base.allow_forgery_protection = original
  end

  let!(:user) { create(:user, verified: true) }

  before do
    Users::AccountErasureService.schedule(user: user)
  end

  it "does not email a sign-in link to a scheduled account", :active_job do
    expect {
      post sessions_passwordless_path, params: { email: user.email }
    }.not_to have_enqueued_mail(UserMailer, :passwordless)

    expect(response).to redirect_to(sign_in_path)
    expect(flash[:alert]).to include("scheduled for deletion")
    expect(SignInToken.where(user_id: user.id).count).to eq(0)
  end

  it "refuses to sign in from a passwordless link issued after scheduling" do
    token = user.sign_in_tokens.create!
    sid = token.signed_id(expires_in: 1.day)

    get edit_sessions_passwordless_path(sid: sid)

    expect(response).to redirect_to(sign_in_path)
    expect(flash[:alert]).to include("scheduled for deletion")
    expect(Session.where(user_id: user.id).count).to eq(0)
  end
end
