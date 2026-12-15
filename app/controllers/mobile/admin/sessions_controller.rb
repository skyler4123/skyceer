# frozen_string_literal: true

# Mobile::Admin::SessionsController — staff (system admin) sign-in. Shell-First
# with a native POST so the post-login redirect stays visible to the Hotwire
# Native shell, which stores the admin mode and starts the 3-tab shell.
# Credentials are valid only for system_role super_admin/admin; a valid employee
# account is rejected with a 422 instead of being redirected or silently
# bounced. Signed-in staff skip the form; signed-in non-staff may re-authenticate.
# Serves Stimulus: Mobile_Admin_Sessions_NewController
# Endpoints: GET /mobile/admin/sign_in(.json), POST /mobile/admin/sign_in
# Docs: docs/MOBILE.md §1, docs/superpowers/specs/2026-12-05-mobile-admin-workspace-design.md
class Mobile::Admin::SessionsController < Mobile::Admin::BaseController
  skip_before_action :authenticate, only: %i[new create]
  skip_before_action :require_staff, only: %i[new create]

  def new
    return redirect_to mobile_admin_home_path if is_signed_in? && current_user&.platform_staff?

    respond_to do |format|
      format.html do
        @page_title = "Staff sign-in · #{SYSTEM_NAME}"
        render_mobile_shell(json_url: mobile_admin_sign_in_path(format: :json))
      end
      format.json { render json: { email: nil } }
    end
  end

  def create
    @email = params[:email]
    user = User.authenticate_by(email: params[:email], password: params[:password])

    return render_sign_in_failure("Invalid email or password") unless user
    return render_sign_in_failure("This account does not have platform staff access.") unless user.platform_staff?

    session_record = user.sessions.create!(single_access_token: SecureRandom.hex(20))
    user.update!(single_access_token: session_record.single_access_token)
    update_cookie(session: session_record, user: user)
    session.delete(:mobile_company_id)
    redirect_to mobile_admin_home_path, notice: "Signed in"
  end

  private

  def render_sign_in_failure(message)
    respond_to do |format|
      format.html do
        @page_title = "Staff sign-in · #{SYSTEM_NAME}"
        render_mobile_shell(
          json_url: mobile_admin_sign_in_path(format: :json),
          action: "new",
          status: :unprocessable_content,
          data: {
            errors: [ message ].to_json,
            values: { email: @email }.to_json
          }
        )
      end
      format.any { head :unprocessable_content }
    end
  end
end
