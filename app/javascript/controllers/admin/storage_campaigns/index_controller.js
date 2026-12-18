import Admin_LayoutController from "controllers/admin/layout_controller"

// Depends on BE: Admin::StorageCampaignsController#index
// Endpoints: GET /admin/storage_campaigns(.json)
export default class Admin_StorageCampaigns_IndexController extends Admin_LayoutController {
  /** @type {Object|null} */ data = null
  /** @type {string|null} */ loadError = null
  /** @type {boolean} */ refreshing = false
  /** @type {string|null} */ confirmKey = null

  STATUS_LABELS = {
    pending: "Pending",
    backfilling: "Backfilling",
    verifying: "Verifying",
    promoting: "Promoting",
    soaking: "Soaking",
    completed: "Completed",
    cancelled: "Cancelled",
    rolled_back: "Rolled back"
  }

  REPLICA_LABELS = {
    pending: "Pending",
    copying: "Copying",
    verified: "Verified",
    failed: "Failed",
    obsolete: "Obsolete",
    cleaned: "Cleaned"
  }

  async connect() {
    super.connect()
    await this.load()

    poll(() => {
      if (this.hasContentTarget) {
        this.renderContent()
        return true
      }
      return false
    })
  }

  async load() {
    try {
      this.data = await fetchJson(`${pathname()}.json`)
      this.loadError = null
    } catch (error) {
      this.loadError = error.errors?.join(", ") || error.message
      toast({ type: "error", message: translate("Could not load storage campaigns.") })
    }
  }

  async refreshStatus() {
    if (this.refreshing) return
    this.refreshing = true
    this.renderContent()
    await this.load()
    this.refreshing = false
    this.renderContent()
  }

  contentHTML() {
    const data = this.data || {}
    const campaigns = data.campaigns || []
    const active = data.active_campaign || null

    return `
      <div class="p-6 space-y-4">
        <div class="flex flex-wrap items-start justify-between gap-3">
          <div>
            <h2 class="text-base font-bold text-foreground">${translate("Storage Sync")}</h2>
            <p class="mt-1 text-sm text-muted-foreground">${translate("Storage provider migrations. This page only observes campaigns; lifecycle actions run as operator console commands.")}</p>
          </div>
          <button type="button"
            data-action="click->${this.identifier}#refreshStatus"
            ${this.refreshing ? "disabled" : ""}
            class="inline-flex items-center gap-2 px-4 py-2 bg-primary hover:bg-primary/90 text-primary-foreground rounded-lg font-medium text-sm cursor-pointer disabled:opacity-50 disabled:cursor-not-allowed">
            <span class="material-symbols-outlined text-[18px]!">${this.refreshing ? "progress_activity" : "refresh"}</span>
            ${this.refreshing ? translate("Refreshing...") : translate("Refresh")}
          </button>
        </div>

        ${this.loadError
          ? `<div class="rounded-lg border border-danger/30 bg-danger/10 p-4 text-sm text-danger">${escapeHtml(this.loadError)}</div>`
          : ""}

        ${this.currentProviderHTML(data)}
        ${this.createPanelHTML(data, active)}
        ${active ? this.activeCampaignHTML(active) : this.emptyStateHTML(campaigns.length)}
        ${this.historyHTML(campaigns, active)}
      </div>
    `
  }

  currentProviderHTML(data) {
    const services = data.services || []
    return `
      <div class="bg-card rounded-xl border border-line">
        <div class="flex items-center justify-between gap-3 px-6 py-4 border-b border-line">
          <div class="flex items-center gap-3 min-w-0">
            <div class="w-10 h-10 rounded-lg bg-primary/10 flex items-center justify-center shrink-0">
              <span class="material-symbols-outlined text-primary text-[22px]!">cloud_sync</span>
            </div>
            <div class="min-w-0">
              <h3 class="text-base font-bold text-foreground">${translate("Current storage provider")}</h3>
              <p class="font-mono text-xs text-muted-foreground truncate">${escapeHtml(data.current_service || "-")} · ${escapeHtml(data.current_service_type || "-")}</p>
            </div>
          </div>
        </div>
        <div class="px-6 py-4 space-y-3">
          <div class="flex flex-wrap gap-2">
            ${services.map((service) => `
              <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-medium ${service.name === data.current_service ? "bg-primary/10 text-primary" : "bg-muted text-muted-foreground"}">
                ${escapeHtml(service.name)} · ${escapeHtml(service.type)}
              </span>`).join("")}
          </div>
          ${this.syncSwitchHTML(data.sync_switch)}
        </div>
      </div>
    `
  }

  createPanelHTML(data, active) {
    if (active) {
      return `
        <div class="rounded-xl border border-line bg-card p-4 text-sm text-muted-foreground">
          ${translate("A campaign is already active.")}
        </div>
      `
    }

    const targets = (data.services || []).filter((service) => service.name !== data.current_service)
    const fields = `
      <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
        <div class="space-y-1">
          <label class="text-[10px] font-bold text-muted-foreground uppercase">${translate("Source storage")}</label>
          <p class="px-3 py-2 border border-line rounded-lg bg-muted text-sm text-foreground font-mono">${escapeHtml(data.current_service || "-")}</p>
        </div>
        <div class="space-y-1">
          <label class="text-[10px] font-bold text-muted-foreground uppercase" for="storage-campaign-target">${translate("Target storage")}</label>
          <select id="storage-campaign-target" name="storage_campaign[target_service]" ${targets.length ? "" : "disabled"}
            class="w-full px-3 py-2 border border-line rounded-lg bg-card text-foreground text-sm disabled:opacity-50">
            ${targets.map((service) => `<option value="${escapeHtml(service.name)}">${escapeHtml(service.name)} · ${escapeHtml(service.type)}</option>`).join("")}
          </select>
        </div>
      </div>
      <div class="flex flex-wrap items-center gap-3 pt-1">
        <button type="submit" ${targets.length ? "" : "disabled"}
          class="inline-flex items-center gap-2 px-4 py-2 bg-primary hover:bg-primary/90 text-primary-foreground rounded-lg font-medium text-sm cursor-pointer disabled:opacity-50 disabled:cursor-not-allowed">
          <span class="material-symbols-outlined text-[18px]!">add</span>
          ${translate("Create campaign")}
        </button>
        <span class="text-xs text-muted-foreground">${targets.length ? translate("Creating only records the campaign (pending); Start begins copying.") : translate("No other storage service is configured in storage.yml.")}</span>
      </div>
    `

    return `
      <div class="bg-card rounded-xl border border-line">
        <div class="px-6 py-4 border-b border-line">
          <h3 class="text-base font-bold text-foreground">${translate("New migration campaign")}</h3>
        </div>
        ${form({
          action: Helpers.admin_storage_campaigns_path(),
          method: "POST",
          attributes: `class="p-6 space-y-3" data-action="submit->${this.identifier}#handleCreateCampaign"`,
          html: fields
        })}
      </div>
    `
  }

  async handleCreateCampaign(event) {
    event.preventDefault()
    const target = new FormData(event.target).get("storage_campaign[target_service]")
    if (!target) {
      toast({ type: "error", message: translate("Select a target storage.") })
      event.target.querySelector("select")?.focus()
      return
    }

    try {
      const response = await fetchJson(Helpers.admin_storage_campaigns_path(), {
        method: "POST",
        body: { storage_campaign: { target_service: target } }
      })
      toast({ type: "success", message: response.message })
      this.confirmKey = null
      await this.load()
      this.renderContent()
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || error.message })
    }
  }

  syncSwitchHTML(switchState) {
    const enabled = switchState && switchState.enabled === true
    const target = (switchState && switchState.target) || "-"
    return `
      <p class="text-sm text-muted-foreground">
        ${translate("Deployment sync switch")}:
        <span class="font-medium ${enabled ? "text-success" : "text-muted-foreground"}">${enabled ? translate("On") : translate("Off")}</span>
        · ${translate("Target storage")}: <span class="font-mono text-xs">${escapeHtml(target)}</span>
      </p>
    `
  }

  emptyStateHTML(campaignCount) {
    if (campaignCount > 0) return ""
    return `
      <div class="rounded-xl border border-line bg-card p-6 text-sm text-muted-foreground">
        <p class="font-medium text-foreground">${translate("No storage migration yet.")}</p>
        <p class="mt-1">${translate("Files are served by the current provider above. When an operator starts a migration campaign, its progress appears here.")}</p>
      </div>
    `
  }

  activeCampaignHTML(campaign) {
    const failed = campaign.failed_recent || []
    return `
      <div class="bg-card rounded-xl border border-line" data-storage-campaign="active">
        <div class="flex flex-wrap items-center justify-between gap-3 px-6 py-4 border-b border-line">
          <div class="min-w-0">
            <h3 class="text-base font-bold text-foreground">${escapeHtml(campaign.source_service)} → ${escapeHtml(campaign.target_service)}</h3>
            <p class="text-xs text-muted-foreground">${translate("Started")}: ${campaign.started_at ? `${Helpers.utcTime(campaign.started_at)} (UTC)` : "-"}</p>
          </div>
          <div class="flex items-center gap-2">
            ${campaign.paused ? `<span class="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-medium bg-warning/10 text-warning">${translate("Paused")}</span>` : ""}
            ${this.statusBadgeHTML(campaign.status)}
          </div>
        </div>

        <div class="p-6 space-y-4">
          ${campaign.sync_enabled_for_target === false && campaign.status !== "soaking"
            ? `<div class="rounded-lg border border-warning/30 bg-warning/10 p-3 text-sm text-warning">${translate("Deployment sync is off or targets a different storage; copying is paused until the deployment matches this campaign.")}</div>`
            : ""}
          ${this.progressBarHTML(translate("Progress (files)"), campaign.progress_files_percent, `${Number(campaign.copied_files || 0).toLocaleString()} / ${Number(campaign.snapshot_total_files || 0).toLocaleString()}`)}
          ${this.progressBarHTML(translate("Progress (bytes)"), campaign.progress_bytes_percent, `${this.humanSize(campaign.copied_bytes)} / ${this.humanSize(campaign.snapshot_total_bytes)}`)}
          ${this.countsGridHTML(campaign.counts || {})}
          <dl class="grid grid-cols-1 sm:grid-cols-3 gap-3">
            ${this.detailRowHTML("Audited", campaign.audited_at ? Helpers.utcTime(campaign.audited_at) : "-")}
            ${this.detailRowHTML("Audit mismatches", Number(campaign.audit_mismatch_count || 0).toLocaleString())}
            ${this.detailRowHTML("Promoted", campaign.promoted_at ? Helpers.utcTime(campaign.promoted_at) : "-")}
          </dl>
          ${this.actionsHTML(campaign)}
          ${failed.length ? this.failedTableHTML(failed) : ""}
        </div>
      </div>
    `
  }

  progressBarHTML(label, percent, detail) {
    const pct = percent === null || percent === undefined ? 0 : Math.min(100, Number(percent))
    return `
      <div>
        <div class="flex items-center justify-between gap-3 text-sm">
          <span class="font-medium text-foreground">${label}</span>
          <span class="text-muted-foreground">${percent === null || percent === undefined ? "-" : `${pct}%`} · ${escapeHtml(detail)}</span>
        </div>
        <div class="mt-1.5 h-2 rounded-full bg-muted overflow-hidden">
          <div class="h-full bg-primary rounded-full" style="width: ${pct}%"></div>
        </div>
      </div>
    `
  }

  countsGridHTML(counts) {
    return `
      <dl class="grid grid-cols-2 sm:grid-cols-3 xl:grid-cols-6 gap-3">
        ${Object.keys(this.REPLICA_LABELS).map((key) => this.countStatHTML(this.REPLICA_LABELS[key], counts[key] || 0)).join("")}
      </dl>
    `
  }

  countStatHTML(label, value) {
    return `
      <div class="rounded-lg border border-line px-3 py-2 min-w-0">
        <dt class="text-[10px] font-bold text-muted-foreground uppercase">${translate(label)}</dt>
        <dd class="mt-0.5 text-sm font-medium text-foreground">${Number(value || 0).toLocaleString()}</dd>
      </div>
    `
  }

  destructiveActions() {
    return ["cancel", "promote", "purge_old", "rollback"]
  }

  confirmPrompt(action) {
    if (action === "cancel") return translate("Cancel this campaign? Target copies will be deleted; the source storage is unchanged.")
    if (action === "promote") return translate("Run the promotion flip? Existing files will switch to the target. Rollback stays available during the soak.")
    if (action === "purge_old") return translate("Purge the old storage copies? This permanently deletes the source copies and ends rollback.")
    return translate("Roll back to the source storage? Promoted files flip back and target copies are deleted.")
  }

  confirmLabel(action) {
    if (action === "cancel") return translate("Yes, cancel campaign")
    if (action === "promote") return translate("Yes, run promotion")
    if (action === "purge_old") return translate("Yes, purge old copies")
    return translate("Yes, roll back")
  }

  actionButtonHTML(campaign, action, label, tone, disabled = false, hint = "") {
    const handler = this.destructiveActions().includes(action) ? "askConfirm" : "runAction"
    const toneClass = {
      primary: "bg-primary hover:bg-primary/90 text-primary-foreground",
      neutral: "border border-line bg-card text-foreground hover:bg-muted",
      danger: "border border-danger/40 bg-card text-danger hover:bg-danger/10"
    }[tone]
    return `
      <span class="inline-flex items-center gap-2">
        <button type="button" ${disabled ? "disabled" : ""}
          data-action="click->${this.identifier}#${handler}" data-id="${escapeHtml(campaign.id)}" data-action-name="${action}"
          class="${toneClass} rounded-lg px-3 py-1.5 text-xs font-bold cursor-pointer disabled:opacity-50 disabled:cursor-not-allowed">${translate(label)}</button>
        ${hint ? `<span class="text-xs text-muted-foreground">${escapeHtml(hint)}</span>` : ""}
      </span>
    `
  }

  confirmBoxHTML(campaign, action) {
    if (this.confirmKey !== `${campaign.id}:${action}`) return ""

    return `
      <div class="mt-2 rounded-lg border border-danger/40 bg-card p-3">
        <p class="text-xs text-foreground">${escapeHtml(this.confirmPrompt(action))}</p>
        <div class="mt-2 flex flex-wrap gap-2">
          <button type="button" class="rounded-lg bg-danger text-danger-foreground px-3 py-1.5 text-xs font-bold cursor-pointer hover:bg-danger/90"
            data-action="click->${this.identifier}#runAction" data-id="${escapeHtml(campaign.id)}" data-action-name="${action}">${escapeHtml(this.confirmLabel(action))}</button>
          <button type="button" class="rounded-lg border border-line bg-card text-foreground px-3 py-1.5 text-xs font-bold cursor-pointer hover:bg-muted"
            data-action="click->${this.identifier}#abortConfirm">${translate("Not now")}</button>
        </div>
      </div>
    `
  }

  actionsHTML(campaign) {
    const counts = campaign.counts || {}
    const buttons = []
    const confirms = []
    const add = (action, label, tone, disabled = false, hint = "") => {
      buttons.push(this.actionButtonHTML(campaign, action, label, tone, disabled, hint))
      if (this.destructiveActions().includes(action)) confirms.push(this.confirmBoxHTML(campaign, action))
    }

    if (campaign.status === "pending") {
      add("start", "Start", "primary")
      add("cancel", "Cancel", "danger")
    } else if (campaign.status === "backfilling") {
      add(campaign.paused ? "resume" : "pause", campaign.paused ? "Resume" : "Pause", "primary")
      if (Number(counts.failed || 0) > 0) add("retry_failed", "Retry failed copies", "neutral")
      add("begin_verification", "Begin verification", "neutral")
      add("cancel", "Cancel", "danger")
    } else if (campaign.status === "verifying") {
      if (Number(counts.failed || 0) > 0) add("retry_failed", "Retry failed copies", "neutral")
      if (!campaign.audited_at || Number(campaign.audit_mismatch_count || 0) > 0 || Number(counts.failed || 0) > 0) {
        add("audit", "Run audit", "primary")
      }
      const mismatch = Number(campaign.audit_mismatch_count || 0)
      const blocked = !campaign.audited_at || mismatch > 0
      add("begin_promotion", "Begin promotion", "neutral", blocked,
        !campaign.audited_at ? translate("Run the audit first.") : mismatch > 0 ? translate("Audit found mismatches.") : "")
      add("cancel", "Cancel", "danger")
    } else if (campaign.status === "promoting") {
      add("promote", "Run promotion", "danger")
      add("mark_promoted", "Mark promoted", "primary")
    } else if (campaign.status === "soaking") {
      add("purge_old", "Purge old copies", "danger")
      add("rollback", "Roll back", "neutral")
    }

    if (!buttons.length) return ""
    return `<div><div class="flex flex-wrap gap-2">${buttons.join("")}</div>${confirms.join("")}</div>`
  }

  askConfirm(event) {
    this.confirmKey = `${event.currentTarget.dataset.id}:${event.currentTarget.dataset.actionName}`
    this.renderContent()
  }

  abortConfirm() {
    this.confirmKey = null
    this.renderContent()
  }

  async runAction(event) {
    const id = event.currentTarget.dataset.id
    const action = event.currentTarget.dataset.actionName
    if (!id || !action) return

    try {
      const response = await fetchJson(`${pathname()}/${id}/${action}`, { method: "POST" })
      toast({ type: "success", message: response.message })
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || error.message })
    }
    this.confirmKey = null
    await this.load()
    this.renderContent()
  }

  failedTableHTML(failed) {
    return `
      <div>
        <h4 class="text-sm font-semibold text-danger">${translate("Failed copies")}</h4>
        <div class="mt-2 overflow-x-auto rounded-lg border border-line">
          <table class="w-full text-sm">
            <thead class="bg-muted">
              <tr>
                <th class="px-4 py-2 text-left text-[10px] font-bold uppercase text-muted-foreground">${translate("Company")}</th>
                <th class="px-4 py-2 text-left text-[10px] font-bold uppercase text-muted-foreground">${translate("Stored File")}</th>
                <th class="px-4 py-2 text-right text-[10px] font-bold uppercase text-muted-foreground">${translate("Size")}</th>
                <th class="px-4 py-2 text-right text-[10px] font-bold uppercase text-muted-foreground">${translate("Attempts")}</th>
                <th class="px-4 py-2 text-left text-[10px] font-bold uppercase text-muted-foreground">${translate("Last error")}</th>
                <th class="px-4 py-2 text-left text-[10px] font-bold uppercase text-muted-foreground">${translate("Last attempt")}</th>
              </tr>
            </thead>
            <tbody class="divide-y divide-line">
              ${failed.map((replica) => `
                <tr>
                  <td class="px-4 py-2 text-foreground">${escapeHtml(replica.company_name || "-")}</td>
                  <td class="px-4 py-2 font-mono text-xs text-muted-foreground">${escapeHtml(replica.stored_file_id || "-")}</td>
                  <td class="px-4 py-2 text-right text-muted-foreground">${this.humanSize(replica.byte_size)}</td>
                  <td class="px-4 py-2 text-right text-muted-foreground">${Number(replica.attempts || 0).toLocaleString()}</td>
                  <td class="px-4 py-2 text-danger break-all">${escapeHtml(replica.last_error || "-")}</td>
                  <td class="px-4 py-2 text-muted-foreground">${replica.last_attempt_at ? Helpers.utcTime(replica.last_attempt_at) : "-"}</td>
                </tr>`).join("")}
            </tbody>
          </table>
        </div>
      </div>
    `
  }

  historyHTML(campaigns, active) {
    const history = campaigns.filter((campaign) => !active || campaign.id !== active.id)
    if (!history.length) return ""
    return `
      <div class="bg-card rounded-xl border border-line">
        <div class="px-6 py-4 border-b border-line">
          <h3 class="text-base font-bold text-foreground">${translate("Migration history")}</h3>
        </div>
        <div class="overflow-x-auto">
          <table class="w-full text-sm">
            <thead class="bg-muted">
              <tr>
                <th class="px-4 py-2 text-left text-[10px] font-bold uppercase text-muted-foreground">${translate("Source")}</th>
                <th class="px-4 py-2 text-left text-[10px] font-bold uppercase text-muted-foreground">${translate("Target")}</th>
                <th class="px-4 py-2 text-left text-[10px] font-bold uppercase text-muted-foreground">${translate("Status")}</th>
                <th class="px-4 py-2 text-right text-[10px] font-bold uppercase text-muted-foreground">${translate("Files")}</th>
                <th class="px-4 py-2 text-right text-[10px] font-bold uppercase text-muted-foreground">${translate("Size")}</th>
                <th class="px-4 py-2 text-left text-[10px] font-bold uppercase text-muted-foreground">${translate("Created")}</th>
              </tr>
            </thead>
            <tbody class="divide-y divide-line">
              ${history.map((campaign) => `
                <tr>
                  <td class="px-4 py-2 font-mono text-xs text-foreground">${escapeHtml(campaign.source_service)}</td>
                  <td class="px-4 py-2 font-mono text-xs text-foreground">${escapeHtml(campaign.target_service)}</td>
                  <td class="px-4 py-2">${this.statusBadgeHTML(campaign.status)}</td>
                  <td class="px-4 py-2 text-right text-muted-foreground">${Number(campaign.snapshot_total_files || 0).toLocaleString()}</td>
                  <td class="px-4 py-2 text-right text-muted-foreground">${this.humanSize(campaign.snapshot_total_bytes)}</td>
                  <td class="px-4 py-2 text-muted-foreground">${campaign.created_at ? Helpers.utcTime(campaign.created_at) : "-"}</td>
                </tr>`).join("")}
            </tbody>
          </table>
        </div>
      </div>
    `
  }

  detailRowHTML(label, value) {
    return `
      <div class="rounded-lg border border-line px-3 py-2 min-w-0">
        <dt class="text-[10px] font-bold text-muted-foreground uppercase">${translate(label)}</dt>
        <dd class="mt-0.5 text-sm text-foreground break-all">${value}</dd>
      </div>
    `
  }

  statusBadgeHTML(status) {
    const label = this.STATUS_LABELS[status] || status
    const tone = {
      completed: "bg-success/10 text-success",
      cancelled: "bg-muted text-muted-foreground",
      rolled_back: "bg-warning/10 text-warning",
      soaking: "bg-primary/10 text-primary",
      promoting: "bg-primary/10 text-primary",
      verifying: "bg-primary/10 text-primary",
      backfilling: "bg-primary/10 text-primary",
      pending: "bg-muted text-muted-foreground"
    }[status] || "bg-muted text-muted-foreground"
    return `<span class="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-medium ${tone}" data-campaign-status="${escapeHtml(status)}">${translate(label)}</span>`
  }

  humanSize(bytes) {
    const n = Number(bytes) || 0
    if (n < 1024) return `${n} B`
    if (n < 1024 * 1024) return `${(n / 1024).toFixed(1)} KB`
    if (n < 1024 ** 3) return `${(n / (1024 * 1024)).toFixed(1)} MB`
    if (n < 1024 ** 4) return `${(n / 1024 ** 3).toFixed(1)} GB`
    return `${(n / 1024 ** 4).toFixed(1)} TB`
  }
}
