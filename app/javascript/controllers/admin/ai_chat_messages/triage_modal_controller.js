import { Controller } from "@hotwired/stimulus"

// Admin triage modal for one AI question. The index controller opens this with
// window.currentAiChatMessage (the serialized row) and
// window.aiChatLabelSuggestions (existing labels) set.
// Depends on BE: Admin::AiChatMessagesController#update
// Endpoints: PATCH /admin/ai_chat_messages/:id
// Docs: docs/AI_CHAT.md
export default class Admin_AiChatMessages_TriageModalController extends Controller {
  static targets = ["labels", "labelInput"]

  /** @type {any|null} */ message = null
  /** @type {string[]} */ labels = []

  connect() {
    this.message = window.currentAiChatMessage || null
    if (!this.message) {
      closeModal()
      return
    }

    this.labels = Array.isArray(this.message.labels) ? [ ...this.message.labels ] : []
    this.element.innerHTML = this.modalHTML()
  }

  modalHTML() {
    return form({
      action: Helpers.admin_ai_chat_message_path(this.message.id),
      method: "PATCH",
      attributes: `class="max-h-[90vh] w-[720px] max-w-[95vw] overflow-y-auto rounded-2xl bg-card p-6 shadow-2xl" data-action="submit->${this.identifier}#handleSubmit"`,
      html: `
        <div class="flex items-start justify-between gap-4">
          <div class="min-w-0">
            <h2 class="text-lg font-bold text-foreground">${translate("Review question")}</h2>
            <p class="mt-1 text-xs text-muted-foreground">
              ${translate("Asked by")} ${escapeHtml(this.message.employee_name || "—")} ·
              ${escapeHtml(this.message.company_name || "—")} ·
              ${Helpers.utcTime(this.message.created_at)}
            </p>
          </div>
          <button type="button" data-action="click->modal#close"
            class="cursor-pointer rounded-full p-2 text-muted-foreground hover:bg-muted hover:text-foreground">
            <span class="material-symbols-outlined">close</span>
          </button>
        </div>

        <div class="mt-4 rounded-lg border border-line bg-muted p-3">
          <p class="whitespace-pre-line text-sm text-foreground">${escapeHtml(this.message.content)}</p>
        </div>

        <div class="mt-4 grid grid-cols-1 gap-4 md:grid-cols-2">
          <div class="flex flex-col gap-1">
            <label for="triage_status" class="text-[10px] font-bold uppercase text-muted-foreground">${translate("Status")}</label>
            <select id="triage_status" name="ai_chat_message[triage_status]" class="input-primary">
              ${selectOptionsHTML(this.statusOptions(), this.message.triage_status)}
            </select>
          </div>

          <div class="flex flex-col gap-1">
            <span class="text-[10px] font-bold uppercase text-muted-foreground">${translate("Labels")}</span>
            <div data-${this.identifier}-target="labels" class="flex flex-wrap gap-1.5">
              ${this.labelsHTML()}
            </div>
            <div class="mt-2 flex items-end gap-2">
              <div class="flex flex-1 flex-col gap-1">
                <label for="new_label" class="text-[10px] font-bold uppercase text-muted-foreground">${translate("Add label")}</label>
                <input id="new_label" data-${this.identifier}-target="labelInput"
                  data-action="keydown.enter->${this.identifier}#addLabel"
                  type="text" maxlength="40" placeholder="${translate("Add label")}" class="input-primary" />
              </div>
              <button type="button" data-action="click->${this.identifier}#addLabel" class="btn-secondary">${translate("Add")}</button>
            </div>
            ${this.suggestionsHTML()}
          </div>
        </div>

        <div class="mt-4 flex flex-col gap-1">
          <label for="notes" class="text-[10px] font-bold uppercase text-muted-foreground">${translate("Notes")}</label>
          <textarea id="notes" name="ai_chat_message[notes]" rows="3"
            placeholder="${translate("Notes are internal to Skyceer.")}" class="input-primary">${escapeHtml(this.message.notes || "")}</textarea>
        </div>

        ${this.message.reviewed_at
          ? `<p class="mt-3 text-xs text-muted-foreground">${translate("Reviewed by")} ${escapeHtml(this.message.reviewed_by?.name || "—")} · ${Helpers.utcTime(this.message.reviewed_at)}</p>`
          : ""}

        <div class="mt-6 flex justify-end gap-3">
          <button type="button" data-action="click->modal#close" class="btn-secondary">${translate("Cancel")}</button>
          <button type="submit" class="btn-primary">${translate("Save")}</button>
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
    const sentinel = `<input type="hidden" name="ai_chat_message[labels][]" value="" />`

    if (this.labels.length === 0) {
      return `${sentinel}<span class="text-sm text-muted-foreground">${translate("No labels yet.")}</span>`
    }

    return sentinel + this.labels.map((label) => `
      <span class="inline-flex items-center gap-1 rounded-full border border-line bg-muted px-2.5 py-1 text-xs text-foreground">
        <input type="hidden" name="ai_chat_message[labels][]" value="${escapeHtml(label)}" />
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
      <div class="mt-2 flex flex-wrap items-center gap-1.5">
        <span class="text-[10px] font-bold uppercase text-muted-foreground">${translate("Suggested labels")}</span>
        ${suggestions.map((label) => `
          <button type="button" data-action="click->${this.identifier}#addSuggestion"
            data-${this.identifier}-label-param="${escapeHtml(label)}"
            class="cursor-pointer rounded-full border border-line bg-card px-2.5 py-1 text-xs text-muted-foreground hover:border-primary hover:text-primary">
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
      const response = await fetchJson(Helpers.admin_ai_chat_message_path(this.message.id), {
        method: "PATCH",
        body: new FormData(event.target)
      })

      reloadThenToast({ type: "success", message: response.message })
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || translate("Failed to save question.") })
    }
  }
}
