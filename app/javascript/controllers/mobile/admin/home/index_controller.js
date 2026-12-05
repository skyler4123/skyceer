import { Controller } from "@hotwired/stimulus"
import { escapeHtml, translate } from "controllers/helpers/ui_helpers"
import { utcTime } from "controllers/helpers/time_helpers"
import {
  mobileMain,
  mobileHeader,
  mobileGreeting,
  mobileStatTile,
  mobileEmptyState,
  renderMobileError
} from "controllers/helpers/mobile_helpers"
import {
  mobileAdminRoleLabel,
  mobileAdminPriorityBadge,
  mobileAdminStatusBadge
} from "controllers/helpers/mobile_admin_helpers"

// Staff system overview — real ticket counts plus the five latest tickets.
// Every value arrives from /mobile/admin/home.json; nothing is fabricated.
// Depends on BE: Mobile::Admin::HomeController#index
// Endpoints: GET /mobile/admin/home(.json)
// Docs: docs/MOBILE.md §4
export default class Mobile_Admin_Home_IndexController extends Controller {
  async connect() {
    try {
      /** @type {{ admin: { name: string, system_role: string },
       *           counts: { open: number, unassigned: number, urgent: number, companies: number },
       *           recent_tickets: any[] }} */
      const data = await fetchJson(this.element.dataset.jsonUrl)
      this.element.innerHTML = this.contentHTML(data)
    } catch (error) {
      renderMobileError(this.element, error, () => this.connect())
    }
  }

  contentHTML({ admin, counts, recent_tickets: recentTickets }) {
    return `
      ${mobileHeader({
        title: "System overview",
        avatarName: admin.name,
        avatarPath: Helpers.mobile_admin_profile_path()
      })}
      ${mobileMain(`
        <div class="flex flex-col gap-4">
          <div>
            <h2 class="text-xl font-bold leading-tight text-foreground">${mobileGreeting(admin.name)}</h2>
            <p class="mt-1 text-sm text-muted-foreground">${escapeHtml(mobileAdminRoleLabel(admin.system_role))}</p>
          </div>

          <div class="grid grid-cols-2 gap-3 md:grid-cols-4">
            ${mobileStatTile({ label: "Open tickets", value: counts.open, icon: "confirmation_number" })}
            ${mobileStatTile({ label: "Unassigned", value: counts.unassigned, icon: "assignment_late" })}
            ${mobileStatTile({ label: "Urgent", value: counts.urgent, icon: "priority_high", hintClass: "text-danger" })}
            ${mobileStatTile({ label: "Companies", value: counts.companies, icon: "apartment" })}
          </div>

          <section class="rounded-xl border border-line bg-card p-4 shadow-sm">
            <div class="flex items-center justify-between gap-2">
              <div class="flex items-center gap-2">
                <span class="material-symbols-outlined text-xl text-primary">support_agent</span>
                <h3 class="text-base font-semibold text-foreground">${translate("Recent tickets")}</h3>
              </div>
              <a href="${Helpers.mobile_admin_tickets_path()}"
                class="text-xs font-semibold text-primary hover:text-primary/80 cursor-pointer">
                ${translate("View all")}
              </a>
            </div>

            <div class="mt-3 flex flex-col gap-2">
              ${recentTickets.length ? recentTickets.map((ticket) => this.ticketHTML(ticket)).join("") : mobileEmptyState({
                title: "No tickets yet",
                hint: "Support tickets will appear here.",
                icon: "support_agent"
              })}
            </div>
          </section>
        </div>
      `)}
    `
  }

  ticketHTML(ticket) {
    return `
      <a href="${Helpers.mobile_admin_ticket_path(ticket.id)}"
        class="flex flex-col gap-1.5 rounded-lg border border-line bg-background p-3 transition-colors hover:bg-muted/40 cursor-pointer">
        <div class="flex items-start justify-between gap-2">
          <span class="min-w-0 truncate text-sm font-semibold text-foreground">${escapeHtml(ticket.name)}</span>
          <span class="shrink-0">${mobileAdminPriorityBadge(ticket.priority)}</span>
        </div>
        <div class="flex flex-wrap items-center gap-x-2 gap-y-1 text-xs text-muted-foreground">
          <span class="truncate">${escapeHtml(ticket.company_name || translate("Unknown company"))}</span>
          <span aria-hidden="true">·</span>
          <span class="truncate">${escapeHtml(ticket.employee_name || "—")}</span>
          <span aria-hidden="true">·</span>
          <span>${utcTime(ticket.updated_at)}</span>
        </div>
        <div class="flex items-center justify-between gap-2">
          ${mobileAdminStatusBadge(ticket.status)}
          <span class="text-xs font-medium text-primary">${translate("View")}</span>
        </div>
      </a>
    `
  }
}
