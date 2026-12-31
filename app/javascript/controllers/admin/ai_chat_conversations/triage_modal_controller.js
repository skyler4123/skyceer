import { Controller } from "@hotwired/stimulus"

// Admin triage modal for one AI conversation. The index/show controllers
// open this with window.currentAiChatConversation (the serialized row)
// and window.aiChatLabelSuggestions (existing labels) set.
// Depends on BE: Admin::AiChatConversationsController#update
// Endpoints: PATCH /admin/ai_chat_conversations/:id
// Docs: docs/AI_CHAT.md
export default class Admin_AiChatConversations_TriageModalController extends Controller {
  static targets = ["labels", "labelInput"]

  /** @type {any|null} */ conversation = null
  /** @type {string[]} */ labels = []

  connect() {
    this.conversation = window.currentAiChatConversation || null
    if (!this.conversation) {
      closeModal()
      return
    }

    this.labels = Array.isArray(this.conversation.labels) ? [ ...this.conversation.labels ] : []
    this.element.innerHTML = this.modalHTML()
  }

  modalHTML() {
    return form({
      action: Helpers.admin_ai_chat_conversation_path(this.conversation.id),
      method: "PATCH",
      attributes: `class="max-h-[90vh] w-[720px] max-w-[95vw] overflow-y-auto rounded-2xl border border-line bg-card p-6 text-left shadow-2xl" data-action="submit->${this.identifier}#handleSubmit"`,
      html: `
        <div class="flex items-start justify-between gap-4 border-b border-line pb-4">
          <div class="min-w-0">
            <h2 class="text-lg font-bold text-foreground">${translate("Review conversation")}</h2>
            <p class="mt-1 text-xs text-muted-foreground">
              ${translate("Asked by")} ${escapeHtml(this.conversation.employee_name || "—")} ·
              ${escapeHtml(this.conversation.company_name || "—")} ·
              ${Helpers.utcTime(this.conversation.created_at)}
            </p>
          </div>
          <button type="button" data-action="click->modal#close"
            class="cursor-pointer rounded-full p-2 text-muted-foreground hover:bg-muted hover:text-foreground">
            <span class="material-symbols-outlined">close</span>
          </button>
        </div>

        <div class="mt-4 rounded-lg border border-line bg-muted p-3">
          <p class="text-xs font-medium uppercase tracking-wider text-muted-foreground">${translate("First question")}</p>
          <p class="mt-1 whitespace-pre-line text-sm text-foreground">${escapeHtml(this.conversation.first_question || "—")}</p>
        </div>

        <div class="mt-4 grid grid-cols-1 gap-4 md:grid-cols-2">
          <div class="flex flex-col gap-1 rounded-xl border border-line bg-background/40 p-4">
            <label for="triage_status" class="text-[10px] font-bold uppercase tracking-wider text-muted-foreground">${translate("Status")}</label>
            <select id="triage_status" name="ai_chat_conversation[triage_status]" class="w-full rounded-lg border border-line bg-card px-3 py-2 text-sm text-foreground outline-none focus:ring-2 focus:ring-primary">
              ${selectOptionsHTML(this.statusOptions(), this.conversation.triage_status)}
            </select>
          </div>

          <div class="flex flex-col gap-1 rounded-xl border border-line bg-background/40 p-4">
            <span class="text-[10px] font-bold uppercase tracking-wider text-muted-foreground">${translate("Labels")}</span>
            <div data-${this.identifier}-target="labels" class="flex min-h-[2.5rem] flex-wrap items-start gap-1.5 rounded-lg border border-line bg-card p-2">
              ${this.labelsHTML()}
            </div>
            <div class="mt-3 flex items-end gap-2">
              <div class="flex flex-1 flex-col gap-1">
                <label for="new_label" class="text-[10px] font-bold uppercase tracking-wider text-muted-foreground">${translate("Add label")}</label>
                <input id="new_label" data-${this.identifier}-target="labelInput"
                  data-action="keydown.enter->${this.identifier}#addLabel"
                  type="text" maxlength="40" placeholder="${translate("Add label")}" class="w-full rounded-lg border border-line bg-card px-3 py-2 text-sm text-foreground outline-none placeholder:text-muted-foreground focus:ring-2 focus:ring-primary" />
              </div>
              <button type="button" data-action="click->${this.identifier}#addLabel" class="inline-flex shrink-0 cursor-pointer items-center rounded-lg border border-line bg-card px-4 py-2 text-sm font-medium text-foreground transition-colors hover:bg-muted">${translate("Add")}</button>
            </div>
            ${this.suggestionsHTML()}
          </div>
        </div>

        <div class="mt-4 flex flex-col gap-1 rounded-xl border border-line bg-background/40 p-4">
          <label for="notes" class="text-[10px] font-bold uppercase tracking-wider text-muted-foreground">${translate("Notes")}</label>
          <textarea id="notes" name="ai_chat_conversation[notes]" rows="3"
            placeholder="${translate("Notes are internal.")}" class="w-full rounded-lg border border-line bg-card px-3 py-2 text-sm text-foreground outline-none placeholder:text-muted-foreground focus:ring-2 focus:ring-primary">${escapeHtml(this.conversation.notes || "")}</textarea>
        </div>

        ${this.conversation.reviewed_at
          ? `<p class="mt-3 text-xs text-muted-foreground">${translate("Reviewed by")} ${escapeHtml(this.conversation.reviewed_by?.name || "—")} · ${Helpers.utcTime(this.conversation.reviewed_at)}</p>`
          : ""}

        <div class="mt-6 flex justify-end gap-3 border-t border-line pt-4">
          <button type="button" data-action="click->modal#close" class="inline-flex cursor-pointer items-center rounded-lg border border-line bg-card px-4 py-2 text-sm font-medium text-foreground transition-colors hover:bg-muted">${translate("Cancel")}</button>
          <button type="submit" class="cursor-pointer rounded-lg bg-primary px-6 py-2 text-sm font-bold text-primary-foreground transition-colors hover:bg-primary/90">${translate("Save")}</button>
        </div>
      `
    })
  }

  statusOptions() {
    return [
      { value: "unreviewed", name: translate("Unreviewed") },
      { value: "reviewing", name: translate("Reviewing") },
      { value: "planned", name: translate("Planned") },
      { value: "resolved", name: translate("Resolved") },
      { value: "dismissed", name: translate("Dismissed") }
    ]
  }

  labelsHTML() {
    // The empty sentinel makes "remove the last label" submit an empty list;
    // without it FormData omits the key and the server keeps the old labels.
    const sentinel = `<input type="hidden" name="ai_chat_conversation[labels][]" value="" />`

    if (this.labels.length === 0) {
      return `${sentinel}<span class="text-sm text-muted-foreground">${translate("No labels yet.")}</span>`
    }

    return sentinel + this.labels.map((label) => `
      <span class="inline-flex items-center gap-1 rounded-full border border-line bg-muted px-2.5 py-1 text-xs text-foreground">
        <input type="hidden" name="ai_chat_conversation[labels][]" value="${escapeHtml(label)}" />
        ${escapeHtml(label)}
        <button type="button" data-action="click->${this.identifier}#removeLabel"
          data-${this.identifier}-label-param="${escapeHtml(label)}"
          class="cursor-pointer text-muted-foreground hover:text-danger">×</button>
      </span>
    `).join("")
  }

  suggestionsHTML() {
    const suggestions = (window.aiChatLabelSuggestions || [])
      .filter((label) => !this.labels.includes(label))
      .slice(0, 12)

    if (suggestions.length === 0) return ""

    return `
      <div class="mt-3 flex flex-wrap items-center gap-1.5 border-t border-line pt-3">
        <span class="text-[10px] font-bold uppercase tracking-wider text-muted-foreground">${translate("Suggested labels")}</span>
        ${suggestions.map((label) => `
          <button type="button" data-action="click->${this.identifier}#addSuggestion"
            data-${this.identifier}-label-param="${escapeHtml(label)}"
            class="cursor-pointer rounded-full border border-line bg-card px-2.5 py-1 text-xs text-muted-foreground transition-colors hover:border-primary hover:bg-muted hover:text-primary">
            ${escapeHtml(label)}
          </button>
        `).join("")}
      </div>
    `
  }

  addLabel(event) {
    event.preventDefault()
    const value = this.labelInputTarget.value.trim().toLowerCase().slice(0, 40)
    if (!value) return

    this.pushLabel(value)
    this.labelInputTarget.value = ""
  }

  addSuggestion(event) {
    event.preventDefault()
    this.pushLabel(event.params.label)
  }

  removeLabel(event) {
    event.preventDefault()
    const { label } = event.params
    this.labels = this.labels.filter((entry) => entry !== label)
    this.renderLabels()
  }

  pushLabel(label) {
    if (!label) return
    if (this.labels.includes(label)) return
    if (this.labels.length >= 12) {
      toast({ type: "warning", message: translate("Up to 12 labels.") })
      return
    }

    this.labels.push(label)
    this.renderLabels()
  }

  renderLabels() {
    this.labelsTarget.innerHTML = this.labelsHTML()
  }

  async handleSubmit(event) {
    event.preventDefault()

    try {
      const response = await fetchJson(Helpers.admin_ai_chat_conversation_path(this.conversation.id), {
        method: "PATCH",
        body: new FormData(event.target)
      })

      reloadThenToast({ type: "success", message: response.message })
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || translate("Failed to save conversation.") })
    }
  }
}
