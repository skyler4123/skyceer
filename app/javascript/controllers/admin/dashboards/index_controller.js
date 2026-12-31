import Admin_LayoutController from "controllers/admin/layout_controller"

// Platform overview for platform staff: owner-slot usage, growth totals, and
// the queues waiting on staff (tickets, AI review, zero-credit companies).
// Every number comes from Admin::DashboardService; nothing is computed here.
// Depends on BE: Admin::DashboardsController#index
// Endpoints: GET /admin/dashboard(.json)
// Docs: docs/superpowers/plans/2026-12-10-admin-dashboard.md
export default class Admin_Dashboards_IndexController extends Admin_LayoutController {
  /** @type {Object|null} */ dashboard = null
  /** @type {string|null} */ loadError = null

  async connect() {
    super.connect()

    try {
      /** @type {Object} */
      const response = await fetchJson(`${pathname()}.json`)
      this.dashboard = response
    } catch (error) {
      const __errDetail = error.errors?.join(", ") || error.message
      this.loadError = __errDetail ? `${translate("Could not load dashboard.")} ${__errDetail}` : translate("Could not load dashboard.")
      toast({ type: "error", message: translate("Could not load dashboard.") })
    }

    poll(() => {
      if (this.hasContentTarget) {
        this.renderContent()
        return true
      }
      return false
    })
  }

  contentHTML() {
    return `
      <div class="p-6 space-y-4">
        <div>
          <h2 class="text-lg font-bold text-foreground">${translate("Dashboard")}</h2>
          <p class="text-sm text-muted-foreground">${translate("Platform growth and items waiting for platform staff. Totals count records across all companies.")}</p>
        </div>

        ${this.loadError
          ? `<div class="rounded-lg border border-danger/30 bg-danger/10 p-4 text-sm text-danger">${escapeHtml(this.loadError)}</div>`
          : this.dashboard ? this.dashboardHTML(this.dashboard) : ""}
      </div>
    `
  }

  dashboardHTML(dashboard) {
    return `
      ${this.headlineTilesHTML(dashboard)}
      ${this.totalsHTML(dashboard)}
      ${this.accountsHTML(dashboard)}
      ${this.waitingHTML(dashboard.waiting)}
    `
  }

  headlineTilesHTML(dashboard) {
    const owners = dashboard.owners || {}
    const usedPct = owners.limit > 0 ? Math.min(100, Math.round((owners.used / owners.limit) * 100)) : 0
    const ownerStatus = owners.status === "closed"
      ? translate("Closed")
      : owners.status === "full"
        ? translate("Full")
        : `${owners.remaining} ${translate("slots left")}`

    return `
      <div class="grid grid-cols-1 gap-3 sm:grid-cols-2 xl:grid-cols-4">
        <div class="rounded-xl border border-line bg-card p-4">
          <p class="text-xs font-bold uppercase text-muted-foreground">${translate("Company owners")}</p>
          <p class="mt-1 text-2xl font-bold text-foreground">${owners.used} / ${owners.limit}</p>
          <div class="mt-2 h-2 rounded-full bg-muted">
            <div class="h-2 rounded-full bg-primary" style="width: ${usedPct}%"></div>
          </div>
          <p class="mt-2 text-sm text-muted-foreground">${ownerStatus}</p>
          <p class="mt-1 text-xs text-muted-foreground">${this.growthText(owners.new_last_30_days)}</p>
        </div>
        ${this.tileHTML(translate("Companies"), dashboard.companies, Helpers.admin_companies_path())}
        ${this.tileHTML(translate("Users"), dashboard.users, null)}
        ${this.tileHTML(translate("Orders"), dashboard.totals?.orders, null)}
      </div>
    `
  }

  tileHTML(label, summary, href) {
    const total = summary?.total ?? 0
    const inner = `
      <p class="text-xs font-bold uppercase text-muted-foreground">${label}</p>
      <p class="mt-1 text-2xl font-bold text-foreground">${Number(total).toLocaleString()}</p>
      <p class="mt-2 text-xs text-muted-foreground">${this.growthText(summary?.new_last_30_days)}</p>
    `
    return href
      ? `<a href="${href}" class="block rounded-xl border border-line bg-card p-4 hover:bg-muted/50">${inner}</a>`
      : `<div class="rounded-xl border border-line bg-card p-4">${inner}</div>`
  }

  growthText(count) {
    return `+${Number(count || 0).toLocaleString()} ${translate("in the last 30 days")}`
  }

  totalsHTML(dashboard) {
    // Orders is already a headline tile, so it is not repeated as a row.
    const rows = [
      ["branches", "Branches"],
      ["departments", "Departments"],
      ["employees", "Employees"],
      ["customers", "Customers"],
      ["suppliers", "Suppliers"],
      ["products", "Products"],
      ["services", "Services"],
      ["invoices", "Invoices"]
    ]

    return `
      <div class="rounded-xl border border-line bg-card">
        <div class="border-b border-line px-6 py-4">
          <h3 class="text-base font-bold text-foreground">${translate("Platform totals")}</h3>
          <p class="text-sm text-muted-foreground">${translate("Records across all companies, and how many were created in the last 30 days.")}</p>
        </div>
        <div class="overflow-x-auto">
          <table class="w-full text-sm">
            <thead>
              <tr class="border-b border-line bg-muted/50 text-left">
                <th class="px-6 py-2 text-xs font-bold uppercase text-muted-foreground">${translate("Total")}</th>
                <th class="px-6 py-2 text-right text-xs font-bold uppercase text-muted-foreground">${translate("Records")}</th>
                <th class="px-6 py-2 text-right text-xs font-bold uppercase text-muted-foreground">${translate("New in 30 days")}</th>
              </tr>
            </thead>
            <tbody class="divide-y divide-line">
              ${rows.map(([key, label]) => this.totalRowHTML(dashboard.totals?.[key], label)).join("")}
            </tbody>
          </table>
        </div>
      </div>
    `
  }

  totalRowHTML(summary, label) {
    return `
      <tr>
        <td class="px-6 py-3 font-medium text-foreground">${translate(label)}</td>
        <td class="px-6 py-3 text-right text-foreground">${Number(summary?.total ?? 0).toLocaleString()}</td>
        <td class="px-6 py-3 text-right text-muted-foreground">+${Number(summary?.new_last_30_days ?? 0).toLocaleString()}</td>
      </tr>
    `
  }

  accountsHTML(dashboard) {
    const byRole = dashboard.users?.by_role || {}
    const rows = [
      ["Company owners", byRole.company_owner],
      ["Employee logins", byRole.company_employee],
      ["Customer logins", byRole.company_customer],
      ["Platform staff", byRole.platform_staff]
    ]

    return `
      <div class="rounded-xl border border-line bg-card">
        <div class="border-b border-line px-6 py-4">
          <h3 class="text-base font-bold text-foreground">${translate("Accounts by role")}</h3>
          <p class="text-sm text-muted-foreground">${translate("Employee logins are user accounts. The Employees total above counts employee records, which may not have a login.")}</p>
        </div>
        <div class="overflow-x-auto">
          <table class="w-full text-sm">
            <tbody class="divide-y divide-line">
              ${rows.map(([label, value]) => `
                <tr>
                  <td class="px-6 py-3 font-medium text-foreground">${translate(label)}</td>
                  <td class="px-6 py-3 text-right text-foreground">${Number(value ?? 0).toLocaleString()}</td>
                </tr>`).join("")}
            </tbody>
          </table>
        </div>
      </div>
    `
  }

  waitingHTML(waiting) {
    const w = waiting || {}
    return `
      <div class="rounded-xl border border-line bg-card">
        <div class="border-b border-line px-6 py-4">
          <h3 class="text-base font-bold text-foreground">${translate("Waiting on you")}</h3>
        </div>
        <div class="grid grid-cols-1 gap-3 p-4 md:grid-cols-3">
          <a href="${Helpers.admin_company_tickets_path()}" class="block rounded-lg border border-line bg-background p-4 hover:bg-muted/50">
            <p class="text-xs font-bold uppercase text-muted-foreground">${translate("Open tickets")}</p>
            <p class="mt-1 text-2xl font-bold text-foreground">${Number(w.open_tickets ?? 0).toLocaleString()}</p>
            <p class="mt-1 text-xs text-muted-foreground">${Number(w.unassigned_tickets ?? 0).toLocaleString()} ${translate("unassigned")} · ${Number(w.urgent_tickets ?? 0).toLocaleString()} ${translate("urgent")}</p>
          </a>
          <a href="${Helpers.admin_ai_chat_conversations_path()}" class="block rounded-lg border border-line bg-background p-4 hover:bg-muted/50">
            <p class="text-xs font-bold uppercase text-muted-foreground">${translate("Unreviewed AI conversations")}</p>
            <p class="mt-1 text-2xl font-bold text-foreground">${Number(w.unreviewed_ai_conversations ?? 0).toLocaleString()}</p>
          </a>
          <a href="${Helpers.admin_company_credits_path()}" class="block rounded-lg border border-line bg-background p-4 hover:bg-muted/50">
            <p class="text-xs font-bold uppercase text-muted-foreground">${translate("Companies with no credits")}</p>
            <p class="mt-1 text-2xl font-bold text-foreground">${Number(w.companies_zero_credits ?? 0).toLocaleString()}</p>
          </a>
        </div>
      </div>
    `
  }
}
