# frozen_string_literal: true

# Mobile::Admin::ProfilesController — Shell-First signed-in staff account card.
# Read-only fields, avatar and the sign-out affordance; no employee/company
# scope and no editable profile on mobile.
# Serves Stimulus: Mobile_Admin_Profiles_ShowController
# Endpoints: GET /mobile/admin/profile(.json)
# Docs: docs/MOBILE.md §3-§4
class Mobile::Admin::ProfilesController < Mobile::Admin::BaseController
  def show
    respond_to do |format|
      format.html do
        @page_title = "Profile"
        render_mobile_shell(json_url: mobile_admin_profile_path(format: :json))
      end
      format.json { render json: { admin: admin_payload } }
    end
  end

  private

  def admin_payload
    {
      name: admin_name,
      email: current_user.email,
      phone_number: current_user.phone_number,
      username: current_user.username,
      system_role: current_user.system_role,
      avatar: current_user.avatar
    }
  end
end
