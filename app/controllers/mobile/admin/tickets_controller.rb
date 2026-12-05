# frozen_string_literal: true

# Mobile::Admin::TicketsController — Shell-First staff ticket pages. The HTML
# carries only the mount div; ticket data and every write come from the existing
# Admin::CompanyTicketsController JSON/actions (one serializer, one workflow).
# There is deliberately no mobile ticket JSON twin.
# Serves Stimulus: Mobile_Admin_Tickets_IndexController,
#                  Mobile_Admin_Tickets_ShowController
# Endpoints: GET /mobile/admin/tickets, GET /mobile/admin/tickets/:id (HTML shell only)
# Docs: docs/MOBILE.md §1-§4
class Mobile::Admin::TicketsController < Mobile::Admin::BaseController
  def index
    @page_title = "Support tickets"
    render_mobile_shell(
      json_url: admin_company_tickets_path(format: :json),
      data: { admin_name: admin_name }
    )
  end
end
