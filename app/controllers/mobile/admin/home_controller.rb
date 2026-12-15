# frozen_string_literal: true

# Mobile::Admin::HomeController — Shell-First system overview for platform staff.
# Counts and the five latest tickets come from persisted data only; there is no
# company scope. Ticket data itself is read through the admin ticket API; this
# payload carries the summary tiles plus a light recent-ticket list.
# Serves Stimulus: Mobile_Admin_Home_IndexController
# Endpoints: GET /mobile/admin/home(.json)
# Docs: docs/MOBILE.md §1-§4
class Mobile::Admin::HomeController < Mobile::Admin::BaseController
  def index
    respond_to do |format|
      format.html do
        @page_title = "System overview"
        render_mobile_shell(json_url: mobile_admin_home_path(format: :json))
      end
      format.json { render json: home_payload }
    end
  end

  private

  def home_payload
    {
      admin: { name: admin_name, system_role: current_user.system_role },
      counts: counts,
      recent_tickets: recent_tickets.map { |ticket| ticket_summary(ticket) }
    }
  end

  def counts
    {
      open: Rails.sync_cache.fetch(CacheKeyService.admin_open_ticket_count, expires_in: CACHE_DEFAULT_EXPIRY) do
        CompanyTicket.open_tickets.count
      end,
      unassigned: CompanyTicket.open_tickets.where(assigned_user_id: nil).count,
      urgent: CompanyTicket.open_tickets.where(priority: :urgent).count,
      companies: Company.count
    }
  end

  def recent_tickets
    @recent_tickets ||= CompanyTicket.includes(:company, :employee).order(updated_at: :desc).limit(5)
  end

  def ticket_summary(ticket)
    {
      id: ticket.id,
      name: ticket.name,
      company_name: ticket.company&.name,
      employee_name: ticket.employee&.name,
      status: ticket.status,
      priority: ticket.priority,
      updated_at: ticket.updated_at
    }
  end
end
