import Admin_LayoutController from "controllers/admin/layout_controller"

// Depends on BE: Admin::SystemAdminsController#index (GET /admin/system_admins.json
// rows + counts, optional ?status= filter), #resend_invitation (POST member action).
// Platform-staff directory: every allowlisted staff email and off-list staff
// account with its authorization status; resend re-mails the password-setup
// link for provisioned accounts only (disabled with a reason otherwise).
export default class Admin_SystemAdmins_IndexController extends Admin_LayoutController {
  /** @type {Array} */ systemAdmins = []
  /** @type {Object} */ counts = {}
  /** @type {string} */ statusFilter = "all"
  /** @type {string|null} */ loadError = null

  async connect() {
    super.connect()
    await this.loadList()

    poll(() => {
      if (this.hasContentTarget) {
        this.renderContent()
        return true
      }
      return false
    })
  }

  async loadList() {
    try {
      const response = await fetchJson(`${Helpers.admin_system_admins_path()}.json?status=${encodeURIComponent(this.statusFilter)}`)
      this.systemAdmins = response.system_admins || []
      this.counts = response.counts || {}
      this.loadError = null
    } catch (error) {
      this.loadError = error.errors?.join(", ") || error.message
      toast({ type: "error", message: translate("Could not load system admins.") })
    }
  }

  async refreshList() {
    await this.loadList()
    if (this.hasContentTarget) this.renderContent()
  }

  statusLabel(status) {
    const labels = {
      active: "Active",
      not_provisioned: "Not provisioned yet",
      conflict: "Account conflict",
      not_authorized: "Not authorized"
    }
    return translate(labels[status] || status)
  }

  roleLabel(role) {
    if (!role) return "—"

    const labels = {
      super_admin: "Super admin",
      admin: "Admin",
      company_owner: "Company Owner",
      company_employee: "Company Employee",
      company_customer: "Company Customer"
    }
    return translate(labels[role] || role)
  }

  blockedReasonText(reason) {
    const reasons = {
      not_provisioned: "No account yet — it is created at the next server boot.",
      conflict: "An account with this email has a different role — fix it before resending.",
      not_authorized: "This email is not authorized for platform staff access.",
      system_account: "System account — invitation emails are not sent to it."
    }
    return translate(reasons[reason] || "")
  }

  setFilter(event) {
    this.statusFilter = event.currentTarget.dataset.status || "all"
    this.refreshList()
  }

  async resendInvitation(event) {
    const { id } = event.currentTarget.dataset

    try {
      const response = await fetchJson(Helpers.resend_invitation_admin_system_admin_path(id), { method: "POST" })
      toast({ type: "success", message: response.message || translate("Done") })
      await this.refreshList()
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || translate("Action failed") })
    }
  }

  adminCellHTML(admin) {
    return `
      <div class="min-w-0">
        <p class="text-sm font-medium text-foreground break-all">${escapeHtml(admin.email)}</p>
        <p class="text-xs text-muted-foreground break-all">${escapeHtml(admin.name || "")}</p>
      </div>
    `
  }

  actionsHTML(admin) {
    if (admin.resend_available) {
      return `<button type="button" class="rounded-lg border border-line bg-card text-foreground px-3 py-1.5 text-xs font-bold cursor-pointer hover:bg-muted"
        data-action="click->${this.identifier}#resendInvitation" data-id="${admin.id}">${translate("Resend invitation email")}</button>`
    }

    return `
      <button type="button" disabled class="rounded-lg border border-line bg-muted text-muted-foreground px-3 py-1.5 text-xs font-bold cursor-not-allowed opacity-60">${translate("Resend invitation email")}</button>
      <p class="mt-1 text-xs text-muted-foreground">${escapeHtml(this.blockedReasonText(admin.resend_blocked_reason))}</p>
    `
  }

  rowHTML(admin) {
    return `
      <tr class="border-b border-line last:border-0">
        <td class="px-4 py-3">${this.adminCellHTML(admin)}</td>
        <td class="px-4 py-3 text-sm text-foreground">${escapeHtml(this.roleLabel(admin.actual_role || admin.expected_role))}</td>
        <td class="px-4 py-3"><span class="inline-block rounded-full bg-muted px-2 py-0.5 text-xs font-bold text-foreground">${escapeHtml(this.statusLabel(admin.status))}</span></td>
        <td class="px-4 py-3 text-sm text-foreground">${admin.created_at ? Helpers.utcTime(admin.created_at) : "—"}</td>
        <td class="px-4 py-3">${this.actionsHTML(admin)}</td>
      </tr>
    `
  }

  filterCount(key) {
    return this.counts[key] || 0
  }

  filterChipHTML(key, label) {
    const active = this.statusFilter === key
    const classes = active
      ? "bg-primary text-primary-foreground border-primary"
      : "bg-card text-foreground border-line hover:bg-muted"

    return `<button type="button" class="rounded-lg border px-3 py-1.5 text-xs font-bold cursor-pointer ${classes}"
      data-action="click->${this.identifier}#setFilter" data-status="${key}">${translate(label)} (${this.filterCount(key === "all" ? "total" : key)})</button>`
  }

  countCardHTML(key, label) {
    return `
      <div class="rounded-xl border border-line bg-card p-4">
        <p class="text-xs font-bold text-muted-foreground">${escapeHtml(translate(label))}</p>
        <p class="mt-1 text-2xl font-bold text-foreground">${key === "total" ? (this.counts.total || 0) : (this.counts[key] || 0)}</p>
      </div>
    `
  }

  contentHTML() {
    const filters = [
      ["all", "All"],
      ["active", "Active"],
      ["not_provisioned", "Not provisioned yet"],
      ["conflict", "Account conflict"],
      ["not_authorized", "Not authorized"]
    ]
    const rows = this.systemAdmins.length > 0
      ? this.systemAdmins.map((admin) => this.rowHTML(admin)).join("")
      : `<tr><td colspan="5" class="px-4 py-8 text-center text-sm text-muted-foreground">${translate("No system admins in this view.")}</td></tr>`

    return `
      <div class="p-6 space-y-4">
        <div>
          <h2 class="text-base font-bold text-foreground">${translate("System Admins")}</h2>
          <p class="mt-1 text-sm text-muted-foreground">${translate("Every platform staff email and its sign-in status. Resending sends a fresh password-setup link (valid 15 minutes) to that admin's email only.")}</p>
        </div>

        ${this.loadError
          ? `<div class="rounded-lg border border-danger/30 bg-danger/10 p-4 text-sm text-danger">${escapeHtml(this.loadError)}</div>`
          : ""}

        <div class="grid grid-cols-2 gap-3 md:grid-cols-5">
          ${this.countCardHTML("total", "Total")}
          ${this.countCardHTML("active", "Active")}
          ${this.countCardHTML("not_provisioned", "Not provisioned yet")}
          ${this.countCardHTML("conflict", "Account conflict")}
          ${this.countCardHTML("not_authorized", "Not authorized")}
        </div>

        <div class="flex flex-wrap gap-2">
          ${filters.map(([key, label]) => this.filterChipHTML(key, label)).join("")}
        </div>

        <div class="rounded-xl border border-line bg-card overflow-x-auto">
          <table class="w-full text-left">
            <thead>
              <tr class="border-b border-line text-xs text-muted-foreground">
                <th class="px-4 py-3 font-bold">${translate("Admin")}</th>
                <th class="px-4 py-3 font-bold">${translate("Role")}</th>
                <th class="px-4 py-3 font-bold">${translate("Status")}</th>
                <th class="px-4 py-3 font-bold">${translate("Account created")}</th>
                <th class="px-4 py-3 font-bold">${translate("Actions")}</th>
              </tr>
            </thead>
            <tbody>${rows}</tbody>
          </table>
        </div>
      </div>
    `
  }
}
