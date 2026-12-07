# app/controllers/jobs_controller.rb

# Host base controller for the Mission Control jobs engine mounted at /jobs
# (config/routes.rb). Every engine controller inherits from here, so the guard
# below covers the whole dashboard.
class JobsController < ApplicationController
  # The app-wide guard redirects to root_path, which inside the engine resolves
  # to the dashboard itself. The super-admin guard owns the redirects instead.
  skip_before_action :authenticate
  before_action :require_super_admin

  private

  # Two gates: this role check runs first, then the engine's HTTP Basic auth
  # (config/initializers/mission_control.rb) before any page renders.
  def require_super_admin
    return if current_user&.system_role_super_admin?

    if current_user
      redirect_to main_app.root_path
    else
      redirect_to main_app.sign_in_path
    end
  end
end
