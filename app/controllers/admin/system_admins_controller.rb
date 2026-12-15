# app/controllers/admin/system_admins_controller.rb
#
# Platform-staff directory (Shell-First): every allowlisted staff email and
# off-list staff-role account with its authorization status, plus resending
# the password-setup invitation for provisioned accounts. Global scope —
# there is NO current_company here; Admin::ApplicationController gates on
# platform staff. Account creation stays boot-provisioned from the allowlists
# (Seed::Global::StaffService); this page only reports and re-mails.
# See docs/AUTHENTICATION.md §9.
#
# Serves Stimulus: Admin_SystemAdmins_IndexController
# Endpoints: GET /admin/system_admins(.json) — rows + status counts (optional ?status= filter);
#            POST /admin/system_admins/:id/resend_invitation(.json) — fresh 15-minute setup link.
class Admin::SystemAdminsController < Admin::ApplicationController
  RESEND_BLOCKED_MESSAGES = {
    not_active: "Only a provisioned platform staff account can be sent an invitation email.",
    system_account: "System accounts are not mailed invitation emails."
  }.freeze

  def index
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json do
        render json: Admin::SystemAdminsService.new(status: params[:status]).call
      end
    end
  end

  def resend_invitation
    user = User.find(params[:id])
    blocked_reason = Admin::SystemAdminsService.resend_blocked_reason(user)
    return render_unprocessable([ RESEND_BLOCKED_MESSAGES.fetch(blocked_reason) ]) if blocked_reason

    UserMailer.with(user: user, company: nil).invitation_instructions.deliver_later
    render json: { success: true, message: "Invitation email sent to #{user.email}." }
  end

  private
    def render_unprocessable(errors)
      render json: { errors: errors }, status: :unprocessable_content
    end
end
