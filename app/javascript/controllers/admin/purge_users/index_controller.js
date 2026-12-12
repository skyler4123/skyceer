import Admin_LayoutController from "controllers/admin/layout_controller"

// Depends on BE: Admin::PurgeUsersController#index (GET /admin/purge_users.json
// rows + counts + pagination), #cancel/#purge_now/#retry (POST member actions).
// Platform-staff monitor + recovery queue for scheduled account purges:
// filter by status, then cancel (restore), purge now, or retry failed rows
// behind an inline two-step confirmation. Scheduling stays user-initiated.
export default class Admin_PurgeUsers_IndexController extends Admin_LayoutController {
  /** @type {Array} */ purgeUsers = []
  /** @type {Object} */ counts = {}
  /** @type {Object} */ pagination = {}
  /** @type {string} */ statusFilter = "active"
  /** @type {string|null} */ loadError = null
  /** @type {string|null} */ confirmKey = null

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
      const response = await fetchJson(`${Helpers.admin_purge_users_path()}.json?status=${encodeURIComponent(this.statusFilter)}`)
      this.purgeUsers = response.purge_users || []
      this.counts = response.counts || {}
      this.pagination = response.pagination || {}
      this.loadError = null
    } catch (error) {
      this.loadError = error.errors?.join(", ") || error.message
      toast({ type: "error", message: translate("Could not load user purges.") })
    }
  }

  async refreshList() {
    await this.loadList()
    if (this.hasContentTarget) this.renderContent()
  }

  statusLabel(status) {
    const labels = {
      pending: "Pending",
      processing: "Processing",
      dead_letter: "Dead letter",
      completed: "Completed",
      cancelled: "Cancelled"
    }
    return translate(labels[status] || status)
  }

  filterCount(key) {
    if (key === "active") {
      return (this.counts.pending || 0) + (this.counts.processing || 0) + (this.counts.dead_letter || 0)
    }
    if (key === "all") {
      return Object.values(this.counts).reduce((sum, value) => sum + (value || 0), 0)
    }
    return this.counts[key] || 0
  }

  setFilter(event) {
    this.statusFilter = event.currentTarget.dataset.status || "active"
    this.confirmKey = null
    this.refreshList()
  }

  askConfirm(event) {
    const { id, actionName: action } = event.currentTarget.dataset
    this.confirmKey = `${id}:${action}`
    if (this.hasContentTarget) this.renderContent()
  }

  abortConfirm() {
    this.confirmKey = null
    if (this.hasContentTarget) this.renderContent()
  }

  actionPath(id, action) {
    if (action === "cancel") return Helpers.cancel_admin_purge_user_path(id)
    if (action === "purge_now") return Helpers.purge_now_admin_purge_user_path(id)
    return Helpers.retry_admin_purge_user_path(id)
  }

  async runAction(event) {
    const { id, actionName: action } = event.currentTarget.dataset

    try {
      const response = await fetchJson(this.actionPath(id, action), { method: "POST" })
      toast({ type: "success", message: response.message || translate("Done") })
      this.confirmKey = null
      await this.refreshList()
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || translate("Action failed") })
    }
  }

  confirmPrompt(action) {
    if (action === "cancel") return translate("Cancel this scheduled deletion? The user will be able to sign in again.")
    if (action === "purge_now") return translate("Purge this account now? This permanently deletes the sign-in account immediately and cannot be undone.")
    return translate("Retry this purge? The purge job will run again.")
  }

  confirmLabel(action) {
    if (action === "cancel") return translate("Yes, cancel purge")
    if (action === "purge_now") return translate("Yes, purge now")
    return translate("Yes, retry purge")
  }

  actionButton(purge, action, label) {
    return `<button type="button" class="rounded-lg border border-line bg-card text-foreground px-3 py-1.5 text-xs font-bold cursor-pointer hover:bg-muted"
      data-action="click->${this.identifier}#askConfirm" data-id="${purge.id}" data-action-name="${action}">${translate(label)}</button>`
  }

  confirmBoxHTML(purge, action) {
    if (this.confirmKey !== `${purge.id}:${action}`) return ""

    return `
      <div class="mt-2 rounded-lg border border-danger/40 bg-card p-3">
        <p class="text-xs text-foreground">${escapeHtml(this.confirmPrompt(action))}</p>
        <div class="mt-2 flex flex-wrap gap-2">
          <button type="button" class="rounded-lg bg-danger text-danger-foreground px-3 py-1.5 text-xs font-bold cursor-pointer hover:bg-danger/90"
            data-action="click->${this.identifier}#runAction" data-id="${purge.id}" data-action-name="${action}">${escapeHtml(this.confirmLabel(action))}</button>
          <button type="button" class="rounded-lg border border-line bg-card text-foreground px-3 py-1.5 text-xs font-bold cursor-pointer hover:bg-muted"
            data-action="click->${this.identifier}#abortConfirm">${translate("Not now")}</button>
        </div>
      </div>
    `
  }

  actionsHTML(purge) {
    const buttons = []

    if (purge.status === "pending") {
      buttons.push(this.actionButton(purge, "cancel", "Cancel purge"))
      buttons.push(this.actionButton(purge, "purge_now", "Purge now"))
    }
    if (purge.status === "dead_letter" || (purge.status === "pending" && purge.attempts > 0)) {
      buttons.push(this.actionButton(purge, "retry", "Retry"))
    }
    if (buttons.length === 0) {
      return `<span class="text-muted-foreground">—</span>`
    }

    const confirms = []
    if (purge.status === "pending") {
      confirms.push(this.confirmBoxHTML(purge, "cancel"), this.confirmBoxHTML(purge, "purge_now"))
    }
    if (purge.status === "dead_letter" || (purge.status === "pending" && purge.attempts > 0)) {
      confirms.push(this.confirmBoxHTML(purge, "retry"))
    }

    return `<div class="flex flex-wrap gap-2">${buttons.join("")}</div>${confirms.join("")}`
  }

  userCellHTML(purge) {
    const email = purge.user_email || translate("Deleted user")
    const subtext = purge.user_email ? (purge.user_name || "") : (purge.user_id || "")

    return `
      <div class="min-w-0">
        <p class="text-sm font-medium text-foreground break-all">${escapeHtml(email)}</p>
        <p class="text-xs text-muted-foreground break-all">${escapeHtml(subtext)}</p>
      </div>
    `
  }

  rowHTML(purge) {
    return `
      <tr class="border-b border-line last:border-0">
        <td class="px-4 py-3">${this.userCellHTML(purge)}</td>
        <td class="px-4 py-3 text-sm text-foreground">${escapeHtml((purge.company_names || []).join(", ") || "—")}</td>
        <td class="px-4 py-3"><span class="inline-block rounded-full bg-muted px-2 py-0.5 text-xs font-bold text-foreground">${escapeHtml(this.statusLabel(purge.status))}</span></td>
        <td class="px-4 py-3">
          <p class="text-sm text-foreground">${purge.purge_at ? Helpers.utcTime(purge.purge_at) : "—"}</p>
          <p class="text-xs text-muted-foreground">${purge.requested_at ? Helpers.utcTime(purge.requested_at) : ""}</p>
        </td>
        <td class="px-4 py-3 text-sm text-foreground">${purge.attempts || 0}</td>
        <td class="px-4 py-3 text-xs text-danger break-words">${escapeHtml(purge.last_error || "—")}</td>
        <td class="px-4 py-3">${this.actionsHTML(purge)}</td>
      </tr>
    `
  }

  filterChipHTML(key, label) {
    const active = this.statusFilter === key
    const classes = active
      ? "bg-primary text-primary-foreground border-primary"
      : "bg-card text-foreground border-line hover:bg-muted"

    return `<button type="button" class="rounded-lg border px-3 py-1.5 text-xs font-bold cursor-pointer ${classes}"
      data-action="click->${this.identifier}#setFilter" data-status="${key}">${translate(label)} (${this.filterCount(key)})</button>`
  }

  countCardHTML(status) {
    return `
      <div class="rounded-xl border border-line bg-card p-4">
        <p class="text-xs font-bold text-muted-foreground">${escapeHtml(this.statusLabel(status))}</p>
        <p class="mt-1 text-2xl font-bold text-foreground">${this.counts[status] || 0}</p>
      </div>
    `
  }

  contentHTML() {
    const filters = [
      ["active", "Active queue"],
      ["pending", "Pending"],
      ["processing", "Processing"],
      ["dead_letter", "Dead letter"],
      ["completed", "Completed"],
      ["cancelled", "Cancelled"],
      ["all", "All"]
    ]
    const rows = this.purgeUsers.length > 0
      ? this.purgeUsers.map((purge) => this.rowHTML(purge)).join("")
      : `<tr><td colspan="7" class="px-4 py-8 text-center text-sm text-muted-foreground">${translate("No account purges in this view.")}</td></tr>`

    return `
      <div class="p-6 space-y-4">
        <div>
          <h2 class="text-base font-bold text-foreground">${translate("User Purges")}</h2>
          <p class="mt-1 text-sm text-muted-foreground">${translate("Scheduled account deletions. Cancel a purge to restore sign-in, purge now to skip the remaining window, or retry a failed purge.")}</p>
        </div>

        ${this.loadError
          ? `<div class="rounded-lg border border-danger/30 bg-danger/10 p-4 text-sm text-danger">${escapeHtml(this.loadError)}</div>`
          : ""}

        <div class="grid grid-cols-2 gap-3 md:grid-cols-5">
          ${this.countCardHTML("pending")}
          ${this.countCardHTML("processing")}
          ${this.countCardHTML("dead_letter")}
          ${this.countCardHTML("completed")}
          ${this.countCardHTML("cancelled")}
        </div>

        <div class="flex flex-wrap gap-2">
          ${filters.map(([key, label]) => this.filterChipHTML(key, label)).join("")}
        </div>

        <div class="rounded-xl border border-line bg-card overflow-x-auto">
          <table class="w-full text-left">
            <thead>
              <tr class="border-b border-line text-xs text-muted-foreground">
                <th class="px-4 py-3 font-bold">${translate("User")}</th>
                <th class="px-4 py-3 font-bold">${translate("Company")}</th>
                <th class="px-4 py-3 font-bold">${translate("Status")}</th>
                <th class="px-4 py-3 font-bold">${translate("Purge date")}</th>
                <th class="px-4 py-3 font-bold">${translate("Attempts")}</th>
                <th class="px-4 py-3 font-bold">${translate("Last error")}</th>
                <th class="px-4 py-3 font-bold">${translate("Actions")}</th>
              </tr>
            </thead>
            <tbody>${rows}</tbody>
          </table>
        </div>

        ${pagination(this.pagination)}
      </div>
    `
  }
}
