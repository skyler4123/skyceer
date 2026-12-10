import Companies_LayoutController from "controllers/companies/layout_controller"

// Depends on BE: Companies::ChatsController#show, #token, and #record_message
// Endpoints:
//   GET  /companies/:company_id/chat         (shell)
//   POST /companies/:company_id/chat/token    (short-lived stream token)
//   POST /companies/:company_id/chat/messages (question log, best-effort)
// Calls: POST {AI_STREAM_URL} (Go ai_stream service) with a bearer token.
// Docs: docs/AI_CHAT.md
export default class Companies_Chats_ShowController extends Companies_LayoutController {
  /** @type {AbortController | null} */ abortController = null
  /** @type {HTMLElement | null} */ chatElement = null
  /** @type {boolean} */ chatMounted = false
  /** @type {boolean} */ loadError = false
  /** @type {string} */ conversationId = crypto.randomUUID()

  async connect() {
    super.connect()

    poll(() => {
      if (!currentCompany() || !this.hasContentTarget) return false
      this.renderContent()
      this.mountChat()
      return true
    })
  }

  disconnect() {
    this.abortStream()
    super.disconnect?.()
  }

  retry() {
    window.location.reload()
  }

  contentHTML() {
    if (this.loadError) {
      return `
        <div class="flex min-h-0 flex-1 flex-col gap-4 p-4 md:p-6">
          ${this.headerHTML()}
          <div class="flex flex-1 flex-col items-center justify-center gap-3 rounded-xl border border-line bg-card p-8 text-center">
            <span class="material-symbols-outlined text-3xl text-danger">error</span>
            <p class="text-sm text-muted-foreground">${translate("Chat is unavailable right now. Reload the page to try again.")}</p>
            <button type="button" class="btn-secondary" data-action="click->companies--chats--show#retry">
              ${translate("Reload")}
            </button>
          </div>
        </div>
      `
    }

    return `
      <div class="flex min-h-0 flex-1 flex-col gap-4 p-4 md:p-6">
        ${this.headerHTML()}
        <div class="h-[calc(100dvh-14rem)] min-h-[420px] flex-1 overflow-hidden rounded-xl border border-line bg-card" data-chat-mount>
          <div class="flex h-full items-center justify-center text-sm text-muted-foreground">
            ${translate("Loading chat...")}
          </div>
        </div>
      </div>
    `
  }

  headerHTML() {
    return `
      <div class="flex flex-col gap-1">
        <h2 class="text-lg font-semibold text-foreground">${translate("Chat")}</h2>
        <p class="text-sm text-muted-foreground">${translate("Ask anything about using Skyceer. The assistant cannot see your company data.")}</p>
        <div class="mt-2 flex items-start gap-2 rounded-lg border border-line bg-muted px-3 py-2">
          <span class="material-symbols-outlined text-[18px]! text-muted-foreground">info</span>
          <p class="text-xs text-muted-foreground">${translate("Questions you send here are recorded and may be reviewed by Skyceer staff to improve the product. Your company cannot see them.")} ${translate("Do not enter personal or sensitive information such as bank details or identity numbers.")}</p>
        </div>
      </div>
    `
  }

  async mountChat() {
    if (this.chatMounted) return
    this.chatMounted = true

    const mount = this.element.querySelector("[data-chat-mount]")
    if (!mount) return

    try {
      await import("deep-chat")
      await customElements.whenDefined("deep-chat")

      const chat = document.createElement("deep-chat")
      chat.setAttribute("style", "display: block; height: 100%; width: 100%;")
      chat.connect = { stream: true, handler: (body, signals) => this.handleStream(body, signals) }
      chat.requestBodyLimits = { maxMessages: 20, totalMessagesMaxCharLength: 20_000 }
      chat.introMessage = {
        text: translate("Hi! I'm Skyceer's AI assistant. Ask me anything about using Skyceer. I can't see your company data.")
      }
      chat.textInput = {
        placeholder: { text: translate("Type your message...") },
        styles: {
          text: { color: "var(--color-foreground)" },
          container: {
            backgroundColor: "var(--color-muted)",
            border: "1px solid var(--color-line)",
            borderRadius: "0.75rem"
          }
        }
      }
      chat.chatStyle = {
        backgroundColor: "var(--color-card)",
        borderRadius: "0.75rem"
      }
      chat.inputAreaStyle = { backgroundColor: "var(--color-card)" }
      chat.messageStyles = {
        default: {
          user: { bubble: { backgroundColor: "var(--color-primary)", color: "var(--color-primary-foreground)" } },
          ai: { bubble: { backgroundColor: "var(--color-muted)", color: "var(--color-foreground)" } }
        }
      }
      chat.errorMessages = { displayServiceErrorMessages: true }

      mount.replaceChildren(chat)
      this.chatElement = chat
    } catch (error) {
      console.error("[AI Chat] deep-chat failed to load", error)
      this.loadError = true
      this.renderContent()
    }
  }

  /**
   * deep-chat owns the UI; this handler owns the network. A fresh Rails token is
   * fetched per message, so an idle page never holds a stale token.
   * @param {{ messages?: Array<{ role?: string, text?: string, files?: Array }> }} body
   * @param {object} signals
   */
  async handleStream(body, signals) {
    this.abortStream()
    const controller = new AbortController()
    this.abortController = controller
    if (signals.stopClicked) signals.stopClicked.listener = () => controller.abort()

    try {
      const messages = this.requestMessages(body)
      if (messages.length === 0) {
        throw new Error(translate("Each message needs text."))
      }

      this.captureQuestion(messages)

      const company = currentCompany()
      const credentials = await fetchJson(Helpers.company_chat_token_path(company.id), { method: "POST" })
      if (controller.signal.aborted) {
        signals.onClose()
        return
      }

      const response = await fetch(credentials.stream_url, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "Authorization": `Bearer ${credentials.token}`
        },
        body: JSON.stringify({ messages }),
        signal: controller.signal
      })

      if (!response.ok) {
        const payload = await response.json().catch(() => ({}))
        throw new Error(payload.errors?.join(", ") || translate("The AI assistant is unavailable."))
      }

      if (!response.body) {
        throw new Error(translate("The AI assistant is unavailable."))
      }

      signals.onOpen()
      await this.readStream(response.body, signals)
      signals.onClose()
    } catch (error) {
      if (error.name === "AbortError" || controller.signal.aborted) {
        signals.onClose()
        return
      }

      controller.abort()
      const message = error.errors?.join(", ") || error.message || translate("The AI assistant is unavailable.")
      toast({ type: "error", message })
      signals.onResponse({ error: message })
      signals.onClose()
    } finally {
      if (this.abortController === controller) this.abortController = null
    }
  }

  /**
   * Best-effort: a capture failure must never block the answer stream.
   * @param {Array<{ role: string, content: string }>} messages
   */
  captureQuestion(messages) {
    const question = [ ...messages ].reverse().find((message) => message.role === "user")?.content
    const company = currentCompany()
    if (!question || !company?.id) return

    fetchJson(Helpers.company_chat_message_path(company.id), {
      method: "POST",
      body: { message: { content: question, conversation_id: this.conversationId } }
    }).catch((error) => console.warn("[AI Chat] question capture failed", error))
  }

  /**
   * @param {{ messages?: Array<{ role?: string, text?: string, files?: Array }> }} body
   * @returns {Array<{ role: string, content: string }>}
   */
  requestMessages(body) {
    return (body?.messages || [])
      .filter((message) => !(message.files || []).length)
      .map((message) => ({
        role: message.role === "user" ? "user" : "assistant",
        content: (message.text || "").trim()
      }))
      .filter((message) => message.content)
  }

  /**
   * @param {ReadableStream<Uint8Array>} stream
   * @param {object} signals
   */
  async readStream(stream, signals) {
    const reader = stream.getReader()
    const decoder = new TextDecoder()
    let buffer = ""

    while (true) {
      const { value, done } = await reader.read()
      if (done) break

      buffer += decoder.decode(value, { stream: true })

      let boundary = buffer.indexOf("\n\n")
      while (boundary !== -1) {
        this.handleEvent(buffer.slice(0, boundary), signals)
        buffer = buffer.slice(boundary + 2)
        boundary = buffer.indexOf("\n\n")
      }
    }

    buffer += decoder.decode()
    if (buffer.trim()) this.handleEvent(buffer, signals)
  }

  /**
   * @param {string} raw
   * @param {object} signals
   */
  handleEvent(raw, signals) {
    const data = raw
      .split("\n")
      .filter((line) => line.startsWith("data:"))
      .map((line) => line.slice(5).trim())
      .join("\n")

    if (!data) return

    let chunk
    try {
      chunk = JSON.parse(data)
    } catch (error) {
      return
    }

    if (chunk.error) throw new Error(chunk.error)
    if (chunk.text) signals.onResponse({ text: chunk.text })
  }

  abortStream() {
    if (!this.abortController) return
    this.abortController.abort()
    this.abortController = null
  }
}
