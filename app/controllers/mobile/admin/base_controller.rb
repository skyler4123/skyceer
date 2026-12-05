# frozen_string_literal: true

# Mobile::Admin::BaseController — Shell-First staff workspace (no company scope).
# Staff are users with system_role super_admin/admin; they may have no Employee
# record. Signed-out visitors go to the staff sign-in, signed-in non-staff get a
# 404 (the staff surface is never hinted at), and the WebSocket token authorizes
# the user channel plus the ticket's company channel on a detail page.
# Docs: docs/MOBILE.md §1-§2, docs/superpowers/specs/2026-12-05-mobile-admin-workspace-design.md
class Mobile::Admin::BaseController < Mobile::BaseController
  layout "mobile_admin"

  include ApplicationController::StaffWebsocketConcern

  before_action :require_staff
  before_action :set_websocket_channels

  private

  def authenticate
    redirect_to mobile_admin_sign_in_path unless is_signed_in?
  end

  def require_staff
    head :not_found unless current_user&.platform_staff?
  end

  def admin_name
    current_user.name.presence ||
      [ current_user.first_name, current_user.last_name ].compact.join(" ").presence ||
      current_user.email
  end
end
