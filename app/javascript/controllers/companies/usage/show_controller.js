import Companies_LayoutController from "controllers/companies/layout_controller"
import ApexCharts from "apexcharts"
import { chartPalette, chartGridColor } from "controllers/helpers/chart_colors"
import { storageHumanSize } from "controllers/helpers/storage_helpers"

// Usage page (System → Usage) — wallet cards, daily chart, always-on Resource
// Logs (settlement detail rows), and the always-visible Storage Logs history.
// Depends on BE: Companies::UsageController#show
// Endpoints: GET <pathname>.json
// Docs: docs/CREDIT_DEDUCTION.md §5.1, docs/STORAGE.md §7

export default class Companies_Usage_ShowController extends Companies_LayoutController {
  static targets = ["usageChart"]

  /** @type {object | null} */ wallet = null
  /** @type {Array<{date: string, total_credits: number}>} */ dailyUsage = []
  /** @type {number} */ todayTotal = 0
  /** @type {number} */ liveDelta = 0
  /** @type {number} */ monthlyTotal = 0
  /** @type {Array<{id: string, action_type: string, change_amount: number, balance_after: number, metadata: { breakdown?: Record<string, { credits: number, count: number }>, total_credits?: number }, description: string | null, created_at: string}>} */ resourceLogs = []
  /** @type {StorageLog[]} */ storageLogs = []

  async connect() {
    super.connect()

    poll(() => {
      if (currentCompany()) {
        this.loadData()
        return true
      }
      return false
    })
  }

  async loadData() {
    try {
      const response = await fetchJson(`${Helpers.company_usage_path(currentCompany().id)}.json`)
      this.wallet = response.wallet
      this.dailyUsage = response.daily_usage || []
      this.todayTotal = response.today_total || 0
      this.liveDelta = response.live_delta || 0
      this.monthlyTotal = response.monthly_total || 0
      this.resourceLogs = response.resource_logs || []
      this.storageLogs = response.storage_logs || []
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || translate("Failed to load usage data") })
    }

    poll(() => {
      if (this.hasContentTarget) {
        this.renderContent()
        this.renderCharts()
        return true
      }
      return false
    })
  }

  async refreshLogs(event) {
    if (event) event.preventDefault()
    await this.loadData()
  }

  renderCharts() {
    const container = this.usageChartTarget
    if (!container) return

    const options = {
      series: [{ name: translate("Credits"), data: this.dailyUsage.map(d => d.total_credits) }],
      chart: { type: "bar", height: 300, toolbar: { show: false } },
      colors: chartPalette(1),
      plotOptions: { bar: { columnWidth: "45%", borderRadius: 2 } },
      dataLabels: { enabled: false },
      xaxis: { categories: this.dailyUsage.map(d => d.date), labels: { style: { fontSize: "11px" } } },
      yaxis: { labels: { style: { fontSize: "11px" } } },
      grid: { borderColor: chartGridColor(), strokeDashArray: 4 },
    }

    const chart = new ApexCharts(container, options)
    chart.render()
  }

  formatCredits(value) {
    return Number(value || 0).toLocaleString("en-US")
  }

  formatLogTime(isoString) {
    return Helpers.companyTime(isoString, "HH:mm:ss")
  }

  formatChange(value) {
    const sign = value > 0 ? "+" : ""
    return `${sign}${this.formatCredits(value)}`
  }

  resourceLogLabel(log) {
    return log.action_type === "resource_usage"
      ? translate("Resource Usage")
      : (log.action_type || "").replace(/_/g, " ")
  }

  resourceLogBreakdown(log) {
    const breakdown = log.metadata?.breakdown
    if (!breakdown || typeof breakdown !== "object") return []
    return Object.entries(breakdown)
      .sort(([left], [right]) => left.localeCompare(right))
      .map(([type, detail]) => ({
        type: type.replace(/_/g, " "),
        count: detail?.count || 0,
        credits: detail?.credits || 0
      }))
  }

  resourceLogDetailRowHTML(breakdown) {
    return `
      <tr class="hidden border-t border-line bg-muted/30">
        <td colspan="5" class="py-2.5 px-4">
          <div class="flex flex-wrap gap-2">
            ${breakdown.map(entry => `
              <span class="inline-flex items-center gap-1.5 rounded-md border border-line bg-card px-2 py-1 text-xs">
                <span class="capitalize text-foreground">${entry.type} ×${entry.count}</span>
                <span class="font-bold text-danger">-${this.formatCredits(entry.credits)}</span>
              </span>
            `).join("")}
          </div>
        </td>
      </tr>
    `
  }

  toggleResourceLogDetails(event) {
    const button = event.currentTarget
    const detailRow = button.closest("tr")?.nextElementSibling
    if (!detailRow) return

    const expanded = detailRow.classList.toggle("hidden") === false
    button.setAttribute("aria-expanded", String(expanded))
    button.querySelector("[data-resource-log-chevron]")?.classList.toggle("rotate-180", expanded)
  }

  resourceLogRowsHTML() {
    return this.resourceLogs.map(log => {
      const breakdown = this.resourceLogBreakdown(log)
      const detailsButton = breakdown.length === 0 ? "" : `
        <button
          type="button"
          data-action="click->${this.identifier}#toggleResourceLogDetails"
          aria-expanded="false"
          aria-label="${translate("Details")}"
          class="inline-flex items-center gap-0.5 ml-2 align-middle px-1.5 py-0.5 rounded-md text-xs font-semibold text-primary hover:bg-primary/10 cursor-pointer"
        >
          <span class="material-symbols-outlined text-[16px]! transition-transform" data-resource-log-chevron>expand_more</span>
          ${translate("Details")}
        </button>
      `
      return `
        <tr class="border-t border-line hover:bg-muted/50">
          <td class="py-2.5 px-4 text-xs text-muted-foreground whitespace-nowrap font-mono">${this.formatLogTime(log.created_at)}</td>
          <td class="py-2.5 px-4 text-sm text-foreground whitespace-nowrap capitalize">${this.resourceLogLabel(log)}</td>
          <td class="py-2.5 px-4 text-sm font-bold whitespace-nowrap ${log.change_amount >= 0 ? "text-success " : "text-danger "}">${this.formatChange(log.change_amount)}</td>
          <td class="py-2.5 px-4 text-sm text-foreground whitespace-nowrap font-mono">${this.formatCredits(log.balance_after)}</td>
          <td class="py-2.5 px-4 text-sm text-muted-foreground">${log.description || "—"}${detailsButton}</td>
        </tr>
        ${breakdown.length === 0 ? "" : this.resourceLogDetailRowHTML(breakdown)}
      `
    }).join("")
  }

  resourceLogBodyHTML() {
    if (this.resourceLogs.length === 0) {
      return `
        <div class="py-10 flex flex-col items-center gap-2 text-center">
          <span class="material-symbols-outlined text-[32px] text-muted-foreground/60">hourglass_empty</span>
          <p class="text-sm text-muted-foreground">${translate("No resource charges yet")}</p>
          <p class="text-xs text-muted-foreground">${translate("Charges appear here after each settlement, every few minutes.")}</p>
        </div>
      `
    }
    return `
      <div class="overflow-x-auto">
        <table class="w-full text-left">
          <thead>
            <tr class="text-[10px] font-bold text-muted-foreground uppercase border-b border-line">
              <th class="py-2 px-4">${translate("Time")}</th>
              <th class="py-2 px-4">${translate("Resource")}</th>
              <th class="py-2 px-4">${translate("Change")}</th>
              <th class="py-2 px-4">${translate("Credits Remaining")}</th>
              <th class="py-2 px-4">${translate("Description")}</th>
            </tr>
          </thead>
          <tbody>${this.resourceLogRowsHTML()}</tbody>
        </table>
      </div>
    `
  }

  formatStorageLogDate(isoString) {
    return Helpers.companyTime(isoString, "YYYY-MM-DD HH:mm")
  }

  storageSkipReasonLabel(reason) {
    const labels = {
      company_suspended: translate("Suspended — not charged"),
      system_company: translate("System company — not charged"),
      no_wallet: translate("No wallet — not charged")
    }
    return labels[reason] || "—"
  }

  storageLogRowsHTML() {
    return this.storageLogs.map(log => `
      <tr class="border-t border-line hover:bg-muted/50">
        <td class="py-2.5 px-4 text-xs text-muted-foreground whitespace-nowrap font-mono">${this.formatStorageLogDate(log.scanned_at)}</td>
        <td class="py-2.5 px-4 text-sm text-foreground whitespace-nowrap">${storageHumanSize(log.total_bytes)}</td>
        <td class="py-2.5 px-4 text-sm text-muted-foreground whitespace-nowrap">${storageHumanSize(log.excess_bytes)}</td>
        <td class="py-2.5 px-4 text-sm font-bold text-foreground whitespace-nowrap font-mono">${this.formatCredits(log.credits_charged)}</td>
        <td class="py-2.5 px-4 text-sm text-muted-foreground">${this.storageSkipReasonLabel(log.skip_reason)}</td>
      </tr>
    `).join("")
  }

  storageLogBodyHTML() {
    if (this.storageLogs.length === 0) {
      return `
        <div class="py-10 flex flex-col items-center gap-2 text-center">
          <span class="material-symbols-outlined text-[32px] text-muted-foreground/60">hard_drive</span>
          <p class="text-sm text-muted-foreground">${translate("No storage history yet")}</p>
          <p class="text-xs text-muted-foreground">${translate("Storage is counted once a day. The first 250 MB is free; only usage above that is charged.")}</p>
        </div>
      `
    }
    return `
      <div class="overflow-x-auto">
        <table class="w-full text-left">
          <thead>
            <tr class="text-[10px] font-bold text-muted-foreground uppercase border-b border-line">
              <th class="py-2 px-4">${translate("Date")}</th>
              <th class="py-2 px-4">${translate("Storage Used")}</th>
              <th class="py-2 px-4">${translate("Over Free Tier")}</th>
              <th class="py-2 px-4">${translate("Credits Charged")}</th>
              <th class="py-2 px-4">${translate("Note")}</th>
            </tr>
          </thead>
          <tbody>${this.storageLogRowsHTML()}</tbody>
        </table>
      </div>
    `
  }

  contentHTML() {
    const planBalance = Number(this.wallet?.subscription_credit_balance || 0)
    const hasPlan = planBalance > 0 || Boolean(this.wallet?.subscription_expires_at)
    const planExpiry = this.wallet?.subscription_expires_at
      ? Helpers.companyTime(this.wallet.subscription_expires_at, Helpers.DATE_FORMAT)
      : null
    const planHint = [
      translate("Plan credits are used first and expire when the plan term ends."),
      planExpiry ? `${translate("Expires")} ${planExpiry}.` : null,
      translate("Self-serve plans are not available yet.")
    ].filter(Boolean).join(" ")

    const cards = [
      ...(hasPlan
        ? [ { label: translate("Plan Credits"), value: this.formatCredits(planBalance), icon: "workspace_premium", color: "bg-primary/10 text-primary", hint: planHint } ]
        : []),
      { label: translate("Promo Credits"), value: this.formatCredits(this.wallet?.promo_credit_balance), icon: "redeem", color: "bg-danger/10 text-danger ", hint: translate("Free promotional credits. Used after plan credits run out.") },
      { label: translate("Main Credits"), value: this.formatCredits(this.wallet?.main_credit_balance), icon: "savings", color: "bg-success/10 text-success ", hint: translate("Credits purchased through top-ups. Used after plan and promotional credits run out.") },
      { label: translate("Used Today"), value: this.formatCredits(this.todayTotal), icon: "today", color: "bg-primary/10 text-primary", hint: translate("Credits consumed since midnight today — already includes the latest-hour amount shown beside it.") },
      { label: translate("Pending Credits"), value: this.formatCredits(this.liveDelta), icon: "hourglass_top", color: "bg-warning/10 text-warning ", hint: translate("Credits queued since the last update (a few minutes ago). Included in Used Today.") },
      { label: translate("Used This Month"), value: this.formatCredits(this.monthlyTotal), icon: "calendar_month", color: "bg-primary/10 text-primary ", hint: translate("Total credits consumed this calendar month.") },
    ]
    const gridCols = hasPlan ? "xl:grid-cols-6" : "xl:grid-cols-5"

    return `
      <div class="p-4 md:p-6 overflow-y-auto space-y-6">
        <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 ${gridCols} gap-4">
          ${cards.map(card => `
            <div class="bg-card rounded-xl border border-line p-5">
              <div class="flex items-center gap-3">
                <div class="size-10 rounded-lg ${card.color} flex items-center justify-center shrink-0">
                  <span class="material-symbols-outlined text-[22px]">${card.icon}</span>
                </div>
                <div class="min-w-0">
                  <div class="flex items-center gap-1">
                    <p class="text-[10px] font-bold text-muted-foreground uppercase truncate">${card.label}</p>
                    <span
                      ${tooltip(card.hint)}
                      class="material-symbols-outlined text-[14px]! text-muted-foreground/60 hover:text-muted-foreground cursor-pointer shrink-0"
                    >info</span>
                  </div>
                  <p class="text-xl font-black text-foreground">${card.value}</p>
                </div>
              </div>
            </div>
          `).join("")}
        </div>

        <div class="bg-card rounded-xl border border-line p-5">
          <div class="flex items-center gap-1.5 mb-4">
            <h3 class="text-sm font-bold text-foreground">${translate("Daily Usage")}</h3>
            <span
              ${tooltip(translate("Credits used per day over the last 7 days."))}
              class="material-symbols-outlined text-[16px] text-muted-foreground/60 hover:text-muted-foreground cursor-pointer"
            >info</span>
          </div>
          <div data-${this.identifier}-target="usageChart"></div>
        </div>

        <div class="bg-card rounded-xl border border-line p-5">
          <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-3 mb-4">
            <div class="flex items-center gap-1.5">
              <h3 class="text-sm font-bold text-foreground">${translate("Resource Logs")}</h3>
              <span
                ${tooltip(translate("Settled resource charges, newest first. New charges appear here after each settlement, every few minutes."))}
                class="material-symbols-outlined text-[16px] text-muted-foreground/60 hover:text-muted-foreground cursor-pointer"
              >info</span>
            </div>
            <button
              type="button"
              data-action="click->${this.identifier}#refreshLogs"
              aria-label="${translate("Refresh")}"
              ${tooltip(translate("Refresh"))}
              class="inline-flex items-center justify-center p-2 text-muted-foreground hover:text-primary hover:bg-primary/10 rounded-lg cursor-pointer "
            >
              <span class="material-symbols-outlined text-[18px]!">refresh</span>
            </button>
          </div>
          ${this.resourceLogBodyHTML()}
        </div>

        <div class="bg-card rounded-xl border border-line p-5">
          <div class="flex items-center gap-1.5 mb-4">
            <h3 class="text-sm font-bold text-foreground">${translate("Storage Logs")}</h3>
            <span
              ${tooltip(translate("Daily storage count and credits charged. Always visible."))}
              class="material-symbols-outlined text-[16px] text-muted-foreground/60 hover:text-muted-foreground cursor-pointer"
            >info</span>
          </div>
          ${this.storageLogBodyHTML()}
        </div>
      </div>
    `
  }
}
