# app/controllers/admin/dashboards_controller.rb
#
# Platform overview (Shell-First). Global scope — there is NO current_company
# here; Admin::ApplicationController gates on platform staff. All counts come
# from Admin::DashboardService so the definitions have one owner.
# Serves Stimulus: Admin_Dashboards_IndexController (dashboard JSON)
# Endpoints: GET /admin/dashboard(.json)
# Docs: docs/superpowers/plans/2026-12-10-admin-dashboard.md
class Admin::DashboardsController < Admin::ApplicationController
  def index
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json { render json: Admin::DashboardService.call }
    end
  end
end
