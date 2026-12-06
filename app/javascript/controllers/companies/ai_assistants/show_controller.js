import Companies_LayoutController from "controllers/companies/layout_controller"
import { marked } from "marked"
import DOMPurify from "dompurify"

const renderMarkdown = (source = "") => DOMPurify.sanitize(marked.parse(String(source ?? "")))

export default class Companies_AiAssistants_ShowController extends Companies_LayoutController {
  // Depends on BE: Companies::AiAssistantsController#create
  // Endpoints: POST /companies/:company_id/ai_assistant.json
  // Docs: docs/AI_ASSISTANT.md
  /** @type {Array<{role: "user" | "assistant", content: string}>} */
  messages = []
  /** @type {boolean} */
  pending = false
  /** @type {string | null} */
  lastError = null
  /** @type {number} */
  requestSequence = 0

  connect() {
    super.connect()

    poll(() => {
      if (this.hasContentTarget) {
        this.renderContent()
        this.syncComposer()
        return true
      }
      return false
    })
  }

  contentHTML() {
    return `
      <div class="mx-auto flex w-full max-w-3xl flex-col px-4 py-6 md:px-8">
        ${this.headerHTML()}
        <div data-ai-assistant-messages aria-live="polite" class="mt-4 flex flex-col gap-3">${this.messagesHTML()}</div>
        <div class="sticky bottom-0 mt-4 border-t border-line bg-card py-3">
          ${this.composerHTML()}
        </div>
      </div>
    `
  }

  headerHTML() {
    return `
      <div class="flex flex-col gap-3 rounded-xl border border-line bg-card p-5 md:flex-row md:items-start md:justify-between">
        <div class="min-w-0">
          <h1 class="text-2xl font-bold text-foreground md:text-3xl">${translate("AI Assistant")}</h1>
          <p class="mt-1 max-w-xl text-sm leading-relaxed text-muted-foreground">
            ${translate("Ask anything. Answers come from Gemini, not from your company data.")}
          </p>
        </div>
        <button type="button"
          data-ai-assistant-new-chat
          data-action="click->${this.identifier}#newChat"
          class="hidden shrink-0 items-center gap-1 self-start rounded-lg border border-line px-3 py-2 text-sm font-medium text-muted-foreground hover:bg-muted hover:text-foreground">
          <span class="material-symbols-outlined text-[18px]!">add</span>
          ${translate("New chat")}
        </button>
      </div>
    `
  }

  messagesHTML() {
    if (this.messages.length === 0 && !this.pending && !this.lastError) {
      return this.emptyStateHTML()
    }

    const bubbles = this.messages.map((message) => (
      message.role === "user"
        ? this.userMessageHTML(message.content)
        : this.assistantMessageHTML(message.content)
    )).join("")

    return `${bubbles}${this.errorBubbleHTML()}${this.pending ? this.pendingHTML() : ""}`
  }

  emptyStateHTML() {
    const suggestions = [
      "Explain a business term in simple words",
      "Draft a short message to a customer",
      "Give me ideas to improve customer service"
    ]

    return `
      <div class="flex flex-col items-center gap-3 rounded-xl border border-line bg-card px-6 py-10 text-center">
        <span class="material-symbols-outlined text-[40px]! text-primary">smart_toy</span>
        <h2 class="text-lg font-semibold text-foreground">${translate("Start a conversation")}</h2>
        <p class="max-w-md text-sm leading-relaxed text-muted-foreground">
          ${translate("Ask a question in the box below. The assistant replies in the language you use.")}
        </p>
        <div class="mt-2 flex w-full max-w-md flex-col gap-2">
          <p class="text-xs font-semibold uppercase tracking-wider text-muted-foreground">${translate("Try asking")}</p>
          ${suggestions.map((text) => `
            <button type="button"
              data-ai-assistant-suggestion="${Helpers.escapeHtml(text)}"
              data-action="click->${this.identifier}#useSuggestion"
              class="rounded-lg border border-line bg-background px-3 py-2 text-left text-sm text-foreground hover:border-primary hover:bg-primary/10">
              ${Helpers.escapeHtml(text)}
            </button>
          `).join("")}
        </div>
      </div>
    `
  }

  userMessageHTML(content) {
    return `
      <div data-ai-assistant-message="user" class="flex justify-end">
        <div class="max-w-[85%] whitespace-pre-wrap break-words rounded-2xl rounded-br-sm bg-primary px-4 py-2.5 text-sm leading-relaxed text-primary-foreground">
          ${Helpers.escapeHtml(content)}
        </div>
      </div>
    `
  }

  assistantMessageHTML(content) {
    return `
      <div data-ai-assistant-message="assistant" class="flex items-start gap-2">
        <span class="material-symbols-outlined mt-1 text-[20px]! text-primary">smart_toy</span>
        <div class="max-w-[85%] space-y-2 break-words rounded-2xl rounded-bl-sm border border-line bg-card px-4 py-2.5 text-sm leading-relaxed text-foreground [&_a]:text-primary [&_a]:underline [&_code]:rounded [&_code]:bg-muted [&_code]:px-1 [&_ol]:list-decimal [&_ol]:pl-5 [&_ul]:list-disc [&_ul]:pl-5">
          ${renderMarkdown(content)}
        </div>
      </div>
    `
  }

  pendingHTML() {
    return `
      <div class="flex items-start gap-2" data-ai-assistant-pending>
        <span class="material-symbols-outlined mt-1 animate-pulse text-[20px]! text-primary">smart_toy</span>
        <div class="rounded-2xl rounded-bl-sm border border-line bg-card px-4 py-2.5 text-sm text-muted-foreground">
          ${translate("Thinking…")}
        </div>
      </div>
    `
  }

  errorBubbleHTML() {
    if (!this.lastError) return ""

    return `
      <div data-ai-assistant-error class="flex items-start gap-2">
        <span class="material-symbols-outlined mt-1 text-[20px]! text-danger">error</span>
        <div class="max-w-[85%] rounded-2xl rounded-bl-sm border border-danger/30 bg-danger/10 px-4 py-2.5 text-sm text-danger">
          <p>${Helpers.escapeHtml(this.lastError)}</p>
          <button type="button"
            data-action="click->${this.identifier}#retry"
            class="mt-2 rounded-lg border border-danger/30 px-2 py-1 text-xs font-semibold hover:bg-danger/10">
            ${translate("Retry")}
          </button>
        </div>
      </div>
    `
  }

  composerHTML() {
    const fields = `
      <textarea
        id="ai-assistant-input"
        name="message"
        data-ai-assistant-input
        rows="2"
        maxlength="4000"
        autocomplete="off"
        aria-label="${translate("Ask anything…")}"
        placeholder="${translate("Ask anything…")}"
        data-action="input->${this.identifier}#onComposerInput keydown->${this.identifier}#onComposerKeydown"
        class="min-h-11 w-full resize-none rounded-lg border border-line bg-background px-3 py-2 text-sm text-foreground placeholder:text-muted-foreground focus:border-primary focus:outline-none focus:ring-1 focus:ring-primary"
      ></textarea>
      <button type="submit"
        data-ai-assistant-send
        aria-label="${translate("Send")}"
        ${tooltip(translate("Send"))}
        class="flex h-11 w-11 shrink-0 items-center justify-center rounded-lg bg-primary text-primary-foreground hover:bg-primary/90 disabled:cursor-not-allowed disabled:opacity-50">
        <span class="material-symbols-outlined text-[20px]!">send</span>
      </button>
    `

    return `
      ${Helpers.form({
        action: Helpers.company_ai_assistant_path(currentCompany().id),
        method: "POST",
        attributes: `data-ai-assistant-form data-action="submit->${this.identifier}#sendMessage" class="flex items-end gap-2"`,
        html: fields
      })}
      <p class="mt-2 text-xs text-muted-foreground">${translate("Enter to send · Shift+Enter for a new line")}</p>
    `
  }

  renderMessages() {
    const container = this.contentTarget.querySelector("[data-ai-assistant-messages]")
    if (!container) return

    container.innerHTML = this.messagesHTML()

    const newChat = this.contentTarget.querySelector("[data-ai-assistant-new-chat]")
    if (newChat) {
      newChat.classList.toggle("hidden", this.messages.length === 0)
      newChat.classList.toggle("inline-flex", this.messages.length > 0)
    }

    this.scrollToLatest()
  }

  syncComposer() {
    if (!this.hasContentTarget) return

    const input = this.contentTarget.querySelector("[data-ai-assistant-input]")
    const button = this.contentTarget.querySelector("[data-ai-assistant-send]")
    if (button) button.disabled = this.pending || !input?.value.trim()
  }

  scrollToLatest() {
    if (this.messages.length === 0 && !this.pending) return

    const last = this.contentTarget.querySelector("[data-ai-assistant-messages]")?.lastElementChild
    last?.scrollIntoView({ behavior: "smooth", block: "nearest" })
  }

  async sendMessage(event) {
    event?.preventDefault()
    if (this.pending) return

    const input = this.contentTarget.querySelector("[data-ai-assistant-input]")
    const content = input?.value.trim()
    if (!content) return

    this.messages.push({ role: "user", content })
    this.lastError = null
    input.value = ""
    this.syncComposer()
    await this.requestAnswer()
  }

  async retry() {
    if (this.pending || this.messages.length === 0) return

    this.lastError = null
    await this.requestAnswer()
  }

  async requestAnswer() {
    const sequence = ++this.requestSequence
    this.pending = true
    this.renderMessages()
    this.syncComposer()

    try {
      const response = await fetchJson(`${Helpers.company_ai_assistant_path(currentCompany().id)}.json`, {
        method: "POST",
        body: { messages: this.messages.map(({ role, content }) => ({ role, content })) }
      })

      if (sequence !== this.requestSequence) return
      this.messages.push({ role: "assistant", content: response.message?.content || "" })
      this.lastError = null
    } catch (error) {
      if (sequence !== this.requestSequence) return
      this.lastError = error.errors?.join(", ") || translate("The assistant could not answer. Please try again.")
      toast({ type: "error", message: this.lastError })
    } finally {
      if (sequence !== this.requestSequence) return
      this.pending = false
      this.renderMessages()
      this.syncComposer()
      this.contentTarget.querySelector("[data-ai-assistant-input]")?.focus()
    }
  }

  newChat() {
    this.requestSequence += 1
    this.messages = []
    this.lastError = null
    this.pending = false

    const input = this.contentTarget.querySelector("[data-ai-assistant-input]")
    if (input) input.value = ""

    this.renderMessages()
    this.syncComposer()
    input?.focus()
  }

  useSuggestion(event) {
    const input = this.contentTarget.querySelector("[data-ai-assistant-input]")
    if (!input) return

    input.value = event.currentTarget.dataset.aiAssistantSuggestion || ""
    input.focus()
    this.syncComposer()
  }

  onComposerInput() {
    this.syncComposer()
  }

  onComposerKeydown(event) {
    if (event.key !== "Enter" || event.shiftKey || event.isComposing) return

    event.preventDefault()
    event.currentTarget.form?.requestSubmit()
  }
}
