# frozen_string_literal: true

require "rails_helper"

# /jobs is the Mission Control jobs engine (config/routes.rb). Access needs both
# gates: a signed-in super_admin session (JobsController#require_super_admin)
# and the engine's HTTP Basic password (config/initializers/mission_control.rb).
RSpec.describe "Jobs dashboard access", type: :request do
  # Credentials the engine actually compares against, not literals.
  let(:basic_auth_credentials) do
    ActionController::HttpAuthentication::Basic.encode_credentials(
      MISSION_CONTROL_USER, MISSION_CONTROL_PASSWORD
    )
  end
  let(:basic_auth_headers) { { "HTTP_AUTHORIZATION" => basic_auth_credentials } }

  def sign_in_as(user)
    get sign_in_for_test_path(email: user.email)
  end

  it "sends a signed-out visitor to sign in without asking for the ops password" do
    get "/jobs"

    # Literal host paths: the bare route helpers resolve to the engine's routes.
    expect(response).to redirect_to("/sign_in")
  end

  it "rejects a company owner even with the ops password" do
    sign_in_as(create(:user, :company_owner))

    get "/jobs", headers: basic_auth_headers

    expect(response).to redirect_to("/")
  end

  it "rejects a platform admin without super admin role" do
    sign_in_as(create(:user, :admin))

    get "/jobs", headers: basic_auth_headers

    expect(response).to redirect_to("/")
  end

  it "still challenges a super admin who has not passed the ops password" do
    sign_in_as(create(:user, :super_admin))

    get "/jobs"

    expect(response).to have_http_status(:unauthorized)
  end

  it "opens the dashboard for a super admin with the ops password" do
    sign_in_as(create(:user, :super_admin))

    get "/jobs", headers: basic_auth_headers

    expect(response).to have_http_status(:ok)
  end
end
