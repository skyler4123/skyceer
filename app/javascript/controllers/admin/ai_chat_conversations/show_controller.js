import Admin_LayoutController from "controllers/admin/layout_controller"
import Admin_AiChatConversations_TriageModalController from "controllers/admin/ai_chat_conversations/triage_modal_controller"

// Admin-only single conversation: header (company, employee, language,
// model, triage) plus the stored user questions in order. Assistant
// answers are never stored, so none are shown. Companies never see this.
// Depends on BE: Admin::AiChatConversationsController#show, #update (triage modal)
// Endpoints: GET /admin/ai_chat_conversations/:id.json
// Docs: docs/AI_CHAT.md
export default class Admin_AiChatConversations_ShowController extends Admin_LayoutController {
  /** @type {any|null} */ conversation = null
  /** @type {any[]} */ messages = []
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
      const response = await fetchJson(`${pathname()}.json`)
      this.conversation = response.ai_chat_conversation || null
      this.messages = response.messages || []
      this.loadError = null
    } catch (error) {
      this.loadError = error.errors?.join(", ") || error.message
      toast({ type: "error", message: translate("Could not load AI conversations.") })
    }
  }

  contentHTML() {
    return `
      <div class="space-y-4 p-4 md:p-6">
        <div class="flex flex-col gap-1">
          <a href="${escapeHtml(Helpers.admin_ai_chat_conversations_path())}"
            class="w-fit text-sm font-medium text-primary hover:underline">${translate("Back to AI Conversations")}</a>
          <h2 class="text-lg font-bold text-foreground">${translate("AI Conversations")}</h2>
        </div>

        ${this.loadError
          ? `<div class="rounded-lg border border-danger/30 bg-danger/10 p-4 text-sm text-danger">${escapeHtml(this.loadError)}</div>`
          : this.conversation ? this.detailHTML() : ""}
      </div>
    `
  }

  detailHTML() {
    const c = this.conversation

    return `
      ${this.metaHTML()}
      <div class="rounded-xl border border-line bg-card p-4">
        <div class="flex items-center justify-between gap-3">
          <h3 class="text-sm font-semibold text-foreground">${translate("Messages")}</h3>
          <button type="button"
            data-action="click->${this.identifier}#openTriageModal"
            class="cursor-pointer rounded-lg px-3 py-1 text-xs font-medium text-primary hover:bg-primary/10">
            ${translate("Review")}
          </button>
        </div>
        ${this.messages.length === 0 ? this.emptyMessagesHTML() : this.messagesHTML()}
      </div>
    `
  }

  metaHTML() {
    const c = this.conversation
    const languageName = c.language === "vi" ? translate("Vietnamese") : translate("English")

    return `
      <div class="grid grid-cols-1 gap-3 md:grid-cols-3">
        <div class="rounded-xl border border-line bg-card p-4">
          <p class="text-xs font-medium uppercase text-muted-foreground">${translate("Company")}</p>
          <p class="mt-1 text-sm text-foreground">
            ${c.company
              ? `<a href="${escapeHtml(Helpers.admin_company_path(c.company.id))}" class="font-medium text-primary hover:underline">${escapeHtml(c.company.name)}</a>`
              : escapeHtml(c.company_name || "—")}
          </p>
        </div>
        <div class="rounded-xl border border-line bg-card p-4">
          <p class="text-xs font-medium uppercase text-muted-foreground">${translate("Employee")}</p>
          <p class="mt-1 text-sm text-foreground">${escapeHtml(c.employee_name || "—")}</p>
        </div>
        <div class="rounded-xl border border-line bg-card p-4">
          <p class="text-xs font-medium uppercase text-muted-foreground">${translate("Status")}</p>
          <p class="mt-1">${this.triageBadgeHTML(c.triage_status)}</p>
        </div>
        <div class="rounded-xl border border-line bg-card p-4">
          <p class="text-xs font-medium uppercase text-muted-foreground">${translate("Language")}</p>
          <p class="mt-1 text-sm text-foreground">${escapeHtml(languageName)}</p>
        </div>
        <div class="rounded-xl border border-line bg-card p-4">
          <p class="text-xs font-medium uppercase text-muted-foreground">${translate("Started")}</p>
          <p class="mt-1 text-sm text-foreground">${c.created_at ? Helpers.utcTime(c.created_at) : "—"}</p>
        </div>
        <div class="rounded-xl border border-line bg-card p-4">
          <p class="text-xs font-medium uppercase text-muted-foreground">${translate("Messages")}</p>
          <p class="mt-1 text-sm text-foreground">${Number(c.message_count || 0).toLocaleString()}</p>
        </div>
      </div>
      ${(c.labels || []).length > 0 ? `
        <div class="flex flex-wrap gap-1.5">
          ${(c.labels || []).map((label) => `
            <span class="rounded-full border border-line bg-muted px-2 py-0.5 text-[10px] text-muted-foreground">${escapeHtml(label)}</span>
          `).join("")}
        </div>` : ""}
      ${c.notes ? `
        <div class="rounded-xl border border-line bg-muted p-4">
          <p class="text-xs font-medium uppercase text-muted-foreground">${translate("Notes")}</p>
          <p class="mt-1 whitespace-pre-line text-sm text-foreground">${escapeHtml(c.notes)}</p>
        </div>` : ""}
    `
  }

  messagesHTML() {
    return `
      <div class="mt-3 space-y-2">
        ${this.messages.map((message) => `
          <div class="rounded-lg border border-line bg-muted p-3">
            <p class="whitespace-pre-line text-sm text-foreground">${escapeHtml(message.content)}</p>
            <p class="mt-1 text-xs text-muted-foreground">${message.created_at ? Helpers.utcTime(message.created_at) : ""}</p>
          </div>
        `).join("")}
      </div>
    `
  }

  emptyMessagesHTML() {
    return `<p class="mt-3 text-sm text-muted-foreground">${translate("No messages stored yet.")}</p>`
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

  openTriageModal(event) {
    event.preventDefault()
    window.currentAiChatConversation = this.conversation
    window.aiChatLabelSuggestions = []

    openModal({ html: `<div data-controller="${identifier(Admin_AiChatConversations_TriageModalController)}"></div>` })
  }
}
