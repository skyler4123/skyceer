import { Controller } from "@hotwired/stimulus"
import { escapeHtml, translate } from "controllers/helpers/ui_helpers"
import { utcTime } from "controllers/helpers/time_helpers"
import {
  mobileMain,
  mobileHeader,
  mobileEmptyState,
  mobileHumanize,
  renderMobileError
} from "controllers/helpers/mobile_helpers"
import {
  mobileAdminPriorityBadge,
  mobileAdminStatusBadge
} from "controllers/helpers/mobile_admin_helpers"

// Staff ticket pool — cross-company list hydrated from the existing admin
// ticket API. Filters are in-memory state; the pager preserves them. There is
// no text search and no periodic polling; pull-to-refresh reloads the page.
// Depends on BE: Mobile::Admin::TicketsController#index + Admin::CompanyTicketsController#index
// Endpoints: GET /mobile/admin/tickets (shell), GET /admin/company_tickets.json?status=&unassigned=1&page=
// Docs: docs/MOBILE.md §4
const STATUS_FILTERS = ["open", "in_progress", "waiting_customer", "resolved", "closed"]

export default class Mobile_Admin_Tickets_IndexController extends Controller {
  /** @type {string|null} */
  status = null

  /** @type {boolean} */
  unassigned = false

  /** @type {number} */
  page = 1

  /** @type {any[]} */
  tickets = []

  /** @type {any} */
  pagination = {}

  /** @type {number} */
  openCount = 0

  /** @type {boolean} */
  loading = false

  async connect() {
    await this.refresh()
  }

  async refresh() {
    if (this.loading) return

    this.loading = true
    this.render()

    try {
      const url = new URL(this.element.dataset.jsonUrl, window.location.origin)
      if (this.status) url.searchParams.set("status", this.status)
      if (this.unassigned) url.searchParams.set("unassigned", "1")
      if (this.page > 1) url.searchParams.set("page", String(this.page))

      const response = await fetchJson(url.pathname + url.search)
      this.tickets = response.company_tickets || []
      this.pagination = response.pagination || {}
      this.openCount = response.open_count || 0
      this.loading = false
      this.render()
    } catch (error) {
      this.loading = false
      renderMobileError(this.element, error, () => this.refresh())
    }
  }

  setStatus(event) {
    event.preventDefault()
    this.status = event.currentTarget.dataset.status || null
    this.page = 1
    this.refresh()
  }

  toggleUnassigned(event) {
    event.preventDefault()
    this.unassigned = !this.unassigned
    this.page = 1
    this.refresh()
  }

  changePage(event) {
    event.preventDefault()
    const page = Number(event.currentTarget.dataset.page)
    if (!page || page < 1) return

    this.page = page
    this.refresh()
  }

  contentHTML() {
    return `
      ${mobileHeader({
        title: "Support tickets",
        avatarName: this.element.dataset.adminName,
        avatarPath: Helpers.mobile_admin_profile_path()
      })}
      ${mobileMain(`
        <div class="flex flex-col gap-3">
          <div class="flex items-center justify-between gap-2">
            <div class="flex items-center gap-2">
              <span class="material-symbols-outlined text-xl text-primary">support_agent</span>
              <h2 class="text-lg font-bold text-foreground">${translate("Support tickets")}</h2>
            </div>
            <span class="inline-flex items-center rounded-md bg-primary/10 px-2 py-0.5 text-xs font-medium text-primary">
              ${translate("%{count} open").replace("%{count}", String(this.openCount))}
            </span>
          </div>

          <div class="flex flex-wrap gap-2">
            ${this.chipHTML(null, "All")}
            ${STATUS_FILTERS.map((status) => this.chipHTML(status, mobileHumanize(status))).join("")}
            <button type="button" data-action="click->${this.identifier}#toggleUnassigned"
              class="cursor-pointer rounded-full border px-3 py-1.5 text-xs font-medium transition-colors ${this.unassigned
                ? "border-primary bg-primary text-primary-foreground"
                : "border-line bg-card text-muted-foreground hover:bg-muted"}">
              ${translate("Unassigned only")}
            </button>
          </div>

          <div class="flex flex-col gap-2">
            ${this.loading
              ? `<div class="rounded-xl border border-line bg-card p-6 text-center text-sm text-muted-foreground">${translate("Loading...")}</div>`
              : this.tickets.length
                ? this.tickets.map((ticket) => this.ticketHTML(ticket)).join("")
                : mobileEmptyState({
                  title: "No tickets match this filter.",
                  hint: "Change the filter or pull to refresh.",
                  icon: "support_agent"
                })}
          </div>

          ${this.pagerHTML()}
        </div>
      `)}
    `
  }

  chipHTML(status, label) {
    const active = this.status === status
    const classes = active
      ? "border-primary bg-primary text-primary-foreground"
      : "border-line bg-card text-muted-foreground hover:bg-muted"
    return `
      <button type="button" data-action="click->${this.identifier}#setStatus" data-status="${status || ""}"
        class="cursor-pointer rounded-full border px-3 py-1.5 text-xs font-medium transition-colors ${classes}">
        ${escapeHtml(translate(label))}
      </button>
    `
  }

  ticketHTML(ticket) {
    const assignee = ticket.assigned_user?.name || ticket.assigned_user?.email
    return `
      <a href="${Helpers.mobile_admin_ticket_path(ticket.id)}"
        class="flex flex-col gap-2 rounded-xl border border-line bg-card p-4 shadow-sm transition-colors hover:border-primary/30 cursor-pointer">
        <div class="flex flex-wrap items-center gap-1.5">
          ${mobileAdminPriorityBadge(ticket.priority)}
          ${mobileAdminStatusBadge(ticket.status)}
          <span class="rounded-md bg-muted/60 px-2 py-0.5 text-[11px] font-medium text-muted-foreground">
            ${escapeHtml(translate(mobileHumanize(ticket.ticket_category)))}
          </span>
          <span class="ml-auto text-xs text-muted-foreground">${utcTime(ticket.updated_at)}</span>
        </div>
        <p class="truncate text-sm font-semibold text-foreground">${escapeHtml(ticket.name)}</p>
        <div class="flex flex-wrap items-center gap-x-2 gap-y-1 text-xs text-muted-foreground">
          <span class="truncate">${escapeHtml(ticket.company?.name || translate("Unknown company"))}</span>
          <span aria-hidden="true">·</span>
          <span class="truncate">${escapeHtml(ticket.employee?.name || "—")}</span>
        </div>
        <p class="text-xs text-muted-foreground">
          ${translate("Assignee")}: ${escapeHtml(assignee || translate("Unassigned"))}
        </p>
      </a>
    `
  }

  pagerHTML() {
    const page = Number(this.pagination.page || 1)
    const last = Number(this.pagination.last || 1)
    if (last <= 1) return ""

    return `
      <div class="flex items-center justify-between gap-2 rounded-xl border border-line bg-card p-2">
        <button type="button" data-action="click->${this.identifier}#changePage" data-page="${page - 1}"
          class="flex h-9 cursor-pointer items-center gap-1 rounded-lg px-3 text-sm font-medium ${page > 1
            ? "text-muted-foreground hover:bg-muted"
            : "cursor-not-allowed text-muted-foreground/50"}" ${page > 1 ? "" : "disabled"}>
          <span class="material-symbols-outlined text-lg">chevron_left</span>
          ${translate("Previous")}
        </button>
        <span class="text-xs font-medium text-muted-foreground">
          ${translate("Page %{page} of %{last}").replace("%{page}", String(page)).replace("%{last}", String(last))}
        </span>
        <button type="button" data-action="click->${this.identifier}#changePage" data-page="${page + 1}"
          class="flex h-9 cursor-pointer items-center gap-1 rounded-lg px-3 text-sm font-medium ${page < last
            ? "text-muted-foreground hover:bg-muted"
            : "cursor-not-allowed text-muted-foreground/50"}" ${page < last ? "" : "disabled"}>
          ${translate("Next")}
          <span class="material-symbols-outlined text-lg">chevron_right</span>
        </button>
      </div>
    `
  }

  render() {
    this.element.innerHTML = this.contentHTML()
  }
}
