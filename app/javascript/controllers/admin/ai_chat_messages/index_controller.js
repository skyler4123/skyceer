import Admin_LayoutController from "controllers/admin/layout_controller"
import Admin_AiChatMessages_TriageModalController from "controllers/admin/ai_chat_messages/triage_modal_controller"

// Admin-only AI question log. Companies never see this page; the Rails side is
// gated by Admin::ApplicationController (platform staff).
// Depends on BE: Admin::AiChatMessagesController#index
// Endpoints: GET /admin/ai_chat_messages.json?q=&company_id=&triage_status=&label=&language=&from=&to=
// Docs: docs/AI_CHAT.md
export default class Admin_AiChatMessages_IndexController extends Admin_LayoutController {
  static targets = ["messagesList"]

  /** @type {any[]} */ messages = []
  /** @type {any} */ pagination = {}
  /** @type {{ companies: any[], statuses: any[], labels: string[], languages: any[] }} */
  filters = { companies: [], statuses: [], labels: [], languages: [] }
  /** @type {{ total: number, unreviewed: number, last_7_days: number, top_labels: any[] }} */
  stats = { total: 0, unreviewed: 0, last_7_days: 0, top_labels: [] }
  /** @type {string|null} */ loadError = null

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
      const response = await fetchJson(`${pathname()}.json${window.location.search}`)
      this.messages = response.ai_chat_messages || []
      this.pagination = response.pagination || {}
      this.filters = response.filters || this.filters
      this.stats = response.stats || this.stats
      this.loadError = null
    } catch (error) {
      this.loadError = error.errors?.join(", ") || error.message
      toast({ type: "error", message: translate("Could not load AI questions.") })
    }
  }

  contentHTML() {
    return `
      <div class="space-y-4 p-4 md:p-6">
        <div class="flex flex-col gap-1">
          <h2 class="text-lg font-bold text-foreground">${translate("AI Questions")}</h2>
          <p class="text-sm text-muted-foreground">${translate("Questions employees ask the AI assistant. Platform staff use this log to improve the product. Companies cannot see it.")}</p>
        </div>

        ${this.loadError
          ? `<div class="rounded-lg border border-danger/30 bg-danger/10 p-4 text-sm text-danger">${escapeHtml(this.loadError)}</div>`
          : `${this.statsHTML()}
             ${this.filtersHTML()}
             ${this.tableSectionHTML()}`}
      </div>
    `
  }

  statsHTML() {
    return `
      <div class="grid grid-cols-1 gap-3 md:grid-cols-4">
        ${this.statCardHTML("Total questions", this.stats.total)}
        ${this.statCardHTML("Unreviewed", this.stats.unreviewed)}
        ${this.statCardHTML("Last 7 days", this.stats.last_7_days)}
        <div class="rounded-xl border border-line bg-card p-4">
          <p class="text-xs font-medium uppercase text-muted-foreground">${translate("Top labels")}</p>
          <div class="mt-2 flex flex-wrap gap-1.5">
            ${(this.stats.top_labels || []).length === 0
              ? `<span class="text-sm text-muted-foreground">—</span>`
              : this.stats.top_labels.map((entry) => this.topLabelHTML(entry)).join("")}
          </div>
        </div>
      </div>
    `
  }

  statCardHTML(label, value) {
    return `
      <div class="rounded-xl border border-line bg-card p-4">
        <p class="text-xs font-medium uppercase text-muted-foreground">${translate(label)}</p>
        <p class="mt-1 text-2xl font-bold text-foreground">${Number(value || 0).toLocaleString()}</p>
      </div>
    `
  }

  topLabelHTML(entry) {
    const params = new URLSearchParams(window.location.search)
    params.set("label", entry.label)
    const href = `${pathname()}?${params.toString()}`

    return `
      <a href="${escapeHtml(href)}"
        class="inline-flex items-center gap-1 rounded-full border border-line bg-muted px-2.5 py-1 text-xs text-foreground hover:border-primary hover:text-primary">
        ${escapeHtml(entry.label)}
        <span class="rounded-full bg-card px-1.5 text-[10px] text-muted-foreground">${Number(entry.count || 0).toLocaleString()}</span>
      </a>
    `
  }

  filtersHTML() {
    const urlParams = new URLSearchParams(window.location.search)
    const companyOptions = (this.filters.companies || []).map((company) => ({ value: company.value, name: company.name }))
    const statusOptions = (this.filters.statuses || []).map((status) => ({ value: status.value, name: translate(status.name) }))
    const labelOptions = (this.filters.labels || []).map((label) => ({ value: label, name: label }))
    const languageOptions = (this.filters.languages || []).map((language) => ({ value: language.value, name: translate(language.name) }))

    return `
      <form method="get" action="${pathname()}" class="rounded-xl border border-line bg-card p-4">
        <div class="grid grid-cols-1 gap-3 md:grid-cols-4">
          <div class="flex flex-col gap-1 md:col-span-2">
            <label for="q" class="text-[10px] font-bold uppercase text-muted-foreground">${translate("Search")}</label>
            <input id="q" name="q" type="text" value="${escapeHtml(urlParams.get("q") || "")}"
              placeholder="${translate("Search questions...")}" class="input-primary" />
          </div>
          <div class="flex flex-col gap-1">
            <label for="company_id" class="text-[10px] font-bold uppercase text-muted-foreground">${translate("Filter by company")}</label>
            <select id="company_id" name="company_id" class="input-primary">
              ${this.optionsHTML(companyOptions, urlParams.get("company_id"), translate("All"))}
            </select>
          </div>
          <div class="flex flex-col gap-1">
            <label for="triage_status" class="text-[10px] font-bold uppercase text-muted-foreground">${translate("Filter by status")}</label>
            <select id="triage_status" name="triage_status" class="input-primary">
              ${this.optionsHTML(statusOptions, urlParams.get("triage_status"), translate("All"))}
            </select>
          </div>
          <div class="flex flex-col gap-1">
            <label for="label" class="text-[10px] font-bold uppercase text-muted-foreground">${translate("Filter by label")}</label>
            <select id="label" name="label" class="input-primary">
              ${this.optionsHTML(labelOptions, urlParams.get("label"), translate("All"))}
            </select>
          </div>
          <div class="flex flex-col gap-1">
            <label for="language" class="text-[10px] font-bold uppercase text-muted-foreground">${translate("Filter by language")}</label>
            <select id="language" name="language" class="input-primary">
              ${this.optionsHTML(languageOptions, urlParams.get("language"), translate("All"))}
            </select>
          </div>
          <div class="flex flex-col gap-1">
            <label for="from" class="text-[10px] font-bold uppercase text-muted-foreground">${translate("From")}</label>
            <input id="from" name="from" type="date" value="${escapeHtml(urlParams.get("from") || "")}" class="input-primary" />
          </div>
          <div class="flex flex-col gap-1">
            <label for="to" class="text-[10px] font-bold uppercase text-muted-foreground">${translate("To")}</label>
            <input id="to" name="to" type="date" value="${escapeHtml(urlParams.get("to") || "")}" class="input-primary" />
          </div>
        </div>
        <div class="mt-3 flex items-center gap-2">
          <button type="submit" class="btn-primary">${translate("Filter")}</button>
          <a href="${pathname()}" class="btn-secondary">${translate("Clear")}</a>
        </div>
      </form>
    `
  }

  // The shared selectOptionsHTML does not escape user-written option names
  // (company names, labels), so this page builds its own escaped options.
  optionsHTML(options = [], selectedValue, defaultLabel) {
    const selected = selectedValue === null || selectedValue === undefined ? "" : String(selectedValue)
    const all = `<option value="">${escapeHtml(defaultLabel)}</option>`

    return all + options.map((option) => {
      const value = String(option.value)
      const isSelected = value === selected ? "selected" : ""
      return `<option value="${escapeHtml(value)}" ${isSelected}>${escapeHtml(option.name)}</option>`
    }).join("")
  }

  tableSectionHTML() {
    return `
      <div class="overflow-x-auto rounded-xl border border-line bg-card">
        ${this.messages.length === 0 ? this.emptyHTML() : this.tableHTML()}
      </div>
      ${this.messages.length === 0 ? "" : `<div class="flex justify-center">${pagination(this.pagination)}</div>`}
    `
  }

  tableHTML() {
    const columns = [
      { key: "created_at", name: translate("Asked") },
      { key: "company_name", name: translate("Company") },
      { key: "employee_name", name: translate("Employee") },
      { key: "content", name: translate("Question") },
      { key: "labels", name: translate("Labels") },
      { key: "triage_status", name: translate("Status") },
      { key: "actions", name: translate("Actions") }
    ]

    return table({
      rows: this.messages,
      columns,
      identifier: this.identifier,
      target: "messagesList",
      renderers: {
        created_at: (value) => `<span class="text-xs text-muted-foreground">${value ? Helpers.utcTime(value) : "—"}</span>`,
        company_name: (value, record) => record.company
          ? `<a href="${escapeHtml(Helpers.admin_company_path(record.company.id))}" class="text-sm font-medium text-primary hover:underline">${escapeHtml(record.company.name)}</a>`
          : `<span class="text-sm text-muted-foreground">—</span>`,
        employee_name: (value) => `<span class="text-sm text-muted-foreground">${escapeHtml(value) || "—"}</span>`,
        content: (value) => `<span ${tooltip(escapeHtml(value))}>${escapeHtml(value)}</span>`,
        labels: (value) => (value || []).length === 0
          ? `<span class="text-sm text-muted-foreground">—</span>`
          : `<div class="flex flex-wrap justify-center gap-1">${(value || []).map((label) => `
              <span class="rounded-full border border-line bg-muted px-2 py-0.5 text-[10px] text-muted-foreground">${escapeHtml(label)}</span>
            `).join("")}</div>`,
        triage_status: (value) => this.triageBadgeHTML(value),
        actions: (value, record) => `
          <button type="button"
            data-action="click->${this.identifier}#openTriageModal"
            data-${this.identifier}-message-id-param="${escapeHtml(record.id)}"
            class="cursor-pointer rounded-lg px-3 py-1 text-xs font-medium text-primary hover:bg-primary/10">
            ${translate("Review")}
          </button>
        `
      }
    })
  }

  triageBadgeHTML(status) {
    const styles = {
      unreviewed: "border-warning/20 bg-warning/10 text-warning",
      reviewing: "border-info/20 bg-info/10 text-info",
      planned: "border-primary/20 bg-primary/10 text-primary",
      resolved: "border-success/20 bg-success/10 text-success",
      dismissed: "border-line bg-muted text-muted-foreground"
    }
    const label = status ? status.charAt(0).toUpperCase() + status.slice(1) : "—"

    return `
      <span class="inline-flex items-center rounded-full border px-2.5 py-1 text-xs font-medium ${styles[status] || styles.dismissed}">
        ${translate(label)}
      </span>
    `
  }

  emptyHTML() {
    const hasQuestions = Number(this.stats.total || 0) > 0
    const title = hasQuestions
      ? translate("No questions match these filters.")
      : translate("No AI questions yet.")
    const hint = hasQuestions
      ? ""
      : `<p class="mt-1 text-sm text-muted-foreground">${translate("Questions asked in AI Assistant → Chat will appear here.")}</p>`

    return `<div class="p-8 text-center"><p class="text-sm font-medium text-foreground">${title}</p>${hint}</div>`
  }

  openTriageModal(event) {
    event.preventDefault()
    const { messageId } = event.params
    window.currentAiChatMessage = this.messages.find((message) => message.id === messageId) || null
    window.aiChatLabelSuggestions = this.filters.labels || []

    openModal({ html: `<div data-controller="${identifier(Admin_AiChatMessages_TriageModalController)}"></div>` })
  }
}
