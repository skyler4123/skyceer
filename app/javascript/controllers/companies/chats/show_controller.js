import Companies_LayoutController from "controllers/companies/layout_controller"
import { fetchStream, consumeSse } from "controllers/helpers/stream_helpers"

// Product chatbot page. Rails issues a 90-second token; this controller owns
// Deep Chat, the token refresh, abort, and the sources panel.
//
// Depends on BE: Companies::ChatsController#session
// Endpoints: POST /companies/:company_id/chat/session
// Docs: docs/AI_CHATBOT.md
export default class Companies_Chats_ShowController extends Companies_LayoutController {
  static targets = ["chat", "sources", "sourceList", "suggestions", "error", "lock"]

  /** @type {Object|null} */ session = null
  /** @type {string} */ tabId = ""
  /** @type {AbortController|null} */ abortController = null
  /** @type {Object|null} */ activeSignals = null
  /** @type {string} */ streamedText = ""
  /** @type {boolean} */ chatLoaded = false
  /** @type {string|null} */ importError = null
  /** @type {string|null} */ sessionError = null
  /** @type {Promise|null} */ sessionPromise = null
  /** @type {boolean} */ mounted = false
  /** @type {boolean} */ locked = false
  /** @type {BroadcastChannel|null} */ lockChannel = null
  /** @type {number|null} */ lockHeartbeat = null

  static LOCK_KEY = "skyceer-ai-chat-tab"
  static LOCK_CHANNEL = "skyceer-ai-chat-lock"
  static LOCK_STALE_MS = 15_000
  static HEARTBEAT_MS = 5_000

  async connect() {
    super.connect()

    this.tabId = this.tabId || crypto.randomUUID()
    this.element.dataset.chatState = "idle"
    this.setupLock()
    this.loadDeepChat()
    this.fetchSession().catch((error) => {
      this.sessionError = error.errors?.join(", ") || error.message
      this.showError(this.sessionError)
    })

    poll(() => {
      if (!this.hasContentTarget) return false
      if (!this.chatLoaded && !this.importError) return false

      this.renderContent()
      if (this.chatLoaded) this.mountChat()
      return true
    })
  }

  disconnect() {
    this.abortStream()
    this.releaseLock()
    if (this.lockHeartbeat) window.clearInterval(this.lockHeartbeat)
    this.lockChannel?.close()
    super.disconnect?.()
  }

  async loadDeepChat() {
    try {
      await import("deep-chat")
      this.chatLoaded = true
    } catch (error) {
      console.error("[Chat] Deep Chat failed to load", error)
      this.importError = translate("The assistant could not load. Reload the page.")
    }
  }

  contentHTML() {
    if (this.importError) return this.centeredMessageHTML(this.importError)
    if (!this.chatLoaded) return this.loadingHTML()

    return `
      <div class="mx-auto w-full max-w-5xl px-4 py-8 md:px-8 space-y-4">
        <div class="flex flex-wrap items-start justify-between gap-3">
          <div class="min-w-0">
            <h1 class="text-2xl font-bold text-foreground">${translate("AI Assistant")}</h1>
            <p class="mt-1 text-sm text-muted-foreground">${translate("Answers from the Skyceer product guide.")}</p>
          </div>
          <button type="button"
            data-action="click->${this.identifier}#newChat"
            class="inline-flex items-center gap-2 px-4 py-2 rounded-lg border border-line bg-card hover:bg-muted text-sm font-medium text-foreground">
            <span class="material-symbols-outlined text-[18px]!">add_comment</span>
            ${translate("New chat")}
          </button>
        </div>

        <div class="rounded-xl border border-warning/30 bg-warning/10 p-4 text-sm text-foreground">
          ${translate("The assistant can't see your company's data and can't make changes. Don't paste passwords or customer details.")}
        </div>

        <div data-${this.identifier}-target="error" hidden class="rounded-xl border border-danger/30 bg-danger/10 p-4 text-sm text-danger"></div>

        <div data-${this.identifier}-target="suggestions" class="flex flex-wrap gap-2">
          ${this.suggestionHTML("Where do I add a product?")}
          ${this.suggestionHTML("Why can't I see Stock?")}
          ${this.suggestionHTML("What does Launch do?")}
        </div>

        <div class="h-[60vh] min-h-[420px] rounded-xl border border-line bg-card overflow-hidden">
          <deep-chat data-${this.identifier}-target="chat" class="block h-full w-full"></deep-chat>
        </div>

        <div data-${this.identifier}-target="sources" hidden class="rounded-xl border border-line bg-card p-4 space-y-2">
          <p class="text-xs font-bold uppercase text-muted-foreground">${translate("Sources")}</p>
          <div data-${this.identifier}-target="sourceList" class="flex flex-wrap gap-2"></div>
        </div>

        <div data-${this.identifier}-target="lock" ${this.locked ? "" : "hidden"} class="rounded-xl border border-warning/30 bg-warning/10 p-4 flex flex-wrap items-center justify-between gap-3">
          <p class="text-sm text-foreground">${translate("The assistant is open in another tab.")}</p>
          <button type="button"
            data-action="click->${this.identifier}#takeOver"
            class="px-4 py-2 rounded-lg bg-primary text-primary-foreground text-sm font-medium">
            ${translate("Use here")}
          </button>
        </div>
      </div>
    `
  }

  loadingHTML() {
    return `
      <div class="mx-auto w-full max-w-5xl px-4 py-8 md:px-8">
        <div class="flex items-center gap-2 text-sm text-muted-foreground">
          <span class="material-symbols-outlined animate-spin">progress_activity</span>
          ${translate("Loading the assistant…")}
        </div>
        <div class="mt-4 h-[60vh] min-h-[420px] animate-pulse rounded-xl border border-line bg-muted/40"></div>
      </div>
    `
  }

  centeredMessageHTML(message) {
    return `
      <div class="mx-auto w-full max-w-3xl px-4 py-10">
        <div class="rounded-xl border border-danger/30 bg-danger/10 p-6 text-sm text-danger">${escapeHtml(message)}</div>
      </div>
    `
  }

  suggestionHTML(prompt) {
    return `
      <button type="button"
        data-action="click->${this.identifier}#useSuggestion"
        data-prompt="${escapeHtml(prompt)}"
        class="rounded-full border border-line bg-card hover:bg-muted px-3 py-1.5 text-sm text-foreground">
        ${escapeHtml(translate(prompt))}
      </button>
    `
  }

  mountChat() {
    if (this.mounted || !this.hasChatTarget) return

    const chat = this.chatTarget
    chat.connect = { handler: (body, signals) => this.handleStream(body, signals) }
    chat.requestBodyLimits = { maxMessages: 16, totalMessagesMaxCharLength: 12000 }
    chat.introMessage = { text: translate("Hi! I can help you find screens and explain what they do.") }
    chat.errorMessages = { displayServiceErrorMessages: true }
    chat.remarkable = { breaks: true, linkTarget: "_blank" }
    chat.chatStyle = {
      width: "100%",
      height: "100%",
      border: "1px solid var(--line)",
      borderRadius: "0.75rem",
      backgroundColor: "var(--card)",
      color: "var(--foreground)"
    }
    chat.messageStyles = {
      default: {
        ai: { bubble: { backgroundColor: "var(--muted)", color: "var(--foreground)" } },
        user: { bubble: { backgroundColor: "var(--primary)", color: "var(--primary-foreground)" } }
      }
    }
    chat.textInput = {
      placeholder: {
        text: translate("Type your question…"),
        style: { color: "var(--muted-foreground)" }
      },
      styles: {
        text: { color: "var(--foreground)" },
        container: { backgroundColor: "var(--card)", borderColor: "var(--line)" }
      }
    }

    this.mounted = true
    this.chatTarget.dataset.chatReady = "true"
    if (this.locked) this.chatTarget.disableSubmitButton?.(true)
    if (this.sessionError) this.showError(this.sessionError)
  }

  async fetchSession() {
    if (this.sessionPromise) return this.sessionPromise

    this.sessionPromise = (async () => {
      const company = currentCompany()
      if (!company) throw new Error(translate("Your session expired. Reload the page."))

      const response = await fetchJson(Helpers.session_company_chat_path(company.id), {
        method: "POST",
        credentials: "same-origin",
        body: { tab_id: this.tabId }
      })
      this.session = {
        streamUrl: response.stream_url,
        sessionId: response.session_id,
        token: response.token,
        expiresAt: Date.parse(response.expires_at)
      }
      this.sessionError = null
      this.clearError()
      return this.session
    })()

    try {
      return await this.sessionPromise
    } finally {
      this.sessionPromise = null
    }
  }

  async ensureToken() {
    if (!this.session || !this.session.expiresAt || this.session.expiresAt - Date.now() < 15_000) {
      await this.fetchSession()
    }
    if (!this.session?.token) throw new Error(translate("The assistant is unavailable. Try again."))
    return this.session.token
  }

  async handleStream(body, signals) {
    this.abortStream()
    this.abortController = new AbortController()
    this.activeSignals = signals
    this.streamedText = ""
    this.hideSuggestions()
    this.element.dataset.chatState = "active"

    signals.onOpen()
    signals.stopClicked.listener = () => this.abortStream()

    try {
      const token = await this.ensureToken()
      const reader = await fetchStream(this.session.streamUrl, {
        headers: { Authorization: `Bearer ${token}` },
        body: {
          session_id: this.session.sessionId,
          tab_id: this.tabId,
          messages: body?.messages || []
        },
        signal: this.abortController.signal
      })

      await consumeSse(reader, async (event) => {
        if (event.text) {
          this.streamedText += event.text
          await signals.onResponse({ text: event.text })
        }
        if (event.sources) this.setSources(event.sources)
        if (event.error) {
          const message = translate(event.error)
          this.showError(message)
          await signals.onResponse({ error: message })
        }
      })

      const safe = this.sanitizeAnswer(this.streamedText)
      if (safe !== this.streamedText) {
        await signals.onResponse({ text: safe, overwrite: true })
        const messages = this.chatTarget?.getMessages?.() || []
        if (messages.length > 0) {
          this.chatTarget.updateMessage({ text: safe }, messages.length - 1)
        }
      }
      signals.onClose()
      this.element.dataset.chatState = "idle"
    } catch (error) {
      if (error.name === "AbortError") {
        signals.onClose()
        this.element.dataset.chatState = "idle"
        return
      }

      if (error.status === 401 && !body.__retried) {
        this.session = null
        await this.fetchSession()
        return this.handleStream({ ...body, __retried: true }, signals)
      }

      const message = translate("The assistant is unavailable. Try again.")
      this.showError(message)
      await signals.onResponse({ error: message })
      signals.onClose()
      this.element.dataset.chatState = "idle"
    } finally {
      this.activeSignals = null
      this.abortController = null
    }
  }

  abortStream() {
    this.abortController?.abort()
    this.activeSignals?.onClose?.()
    this.abortController = null
    this.activeSignals = null
    this.element.dataset.chatState = "idle"
  }

  setSources(labels) {
    if (!this.hasSourcesTarget || !this.hasSourceListTarget) return

    const unique = [...new Set(labels || [])]
    this.sourcesTarget.hidden = unique.length === 0
    this.sourceListTarget.innerHTML = unique.map((label) => {
      const translated = String(label)
        .split(" → ")
        .map((part) => translate(part))
        .join(" → ")
      return `<span class="rounded-full border border-line bg-muted px-2.5 py-1 text-xs text-foreground">${escapeHtml(translated)}</span>`
    }).join("")
  }

  hideSuggestions() {
    if (this.hasSuggestionsTarget) this.suggestionsTarget.hidden = true
  }

  newChat() {
    this.abortStream()
    this.chatTarget?.clearMessages(true)
    this.streamedText = ""
    this.setSources([])
    if (this.hasSuggestionsTarget) this.suggestionsTarget.hidden = false
    this.clearError()
    this.chatTarget?.focusInput?.()
  }

  useSuggestion(event) {
    const prompt = event.currentTarget.dataset.prompt
    if (!prompt) return

    this.chatTarget?.submitUserMessage({ text: prompt })
    this.hideSuggestions()
  }

  setupLock() {
    this.lockChannel = new BroadcastChannel(this.constructor.LOCK_CHANNEL)
    this.lockChannel.onmessage = (event) => this.handleLockMessage(event.data)
    this.boundPageHide = () => this.releaseLock()
    window.addEventListener("pagehide", this.boundPageHide)

    const stored = this.readLock()
    if (stored && stored.tabId !== this.tabId && this.lockIsFresh(stored)) {
      this.lockChat()
    } else {
      this.claimLock()
    }

    this.lockHeartbeat = window.setInterval(() => this.heartbeatLock(), this.constructor.HEARTBEAT_MS)
  }

  handleLockMessage(message) {
    if (!message || message.tabId === this.tabId) return

    if (message.type === "CLAIM") {
      this.lockChat()
    } else if (message.type === "RELEASE" && this.locked) {
      const stored = this.readLock()
      if (!stored || !this.lockIsFresh(stored)) this.claimLock()
    }
  }

  heartbeatLock() {
    const stored = this.readLock()
    if (this.locked) {
      if (!stored || !this.lockIsFresh(stored)) this.claimLock()
      return
    }
    if (stored && stored.tabId !== this.tabId && this.lockIsFresh(stored)) {
      this.lockChat()
      return
    }
    this.writeLock()
  }

  claimLock() {
    this.writeLock()
    this.lockChannel?.postMessage({ type: "CLAIM", tabId: this.tabId })
    this.unlockChat()
  }

  releaseLock() {
    const stored = this.readLock()
    if (stored?.tabId === this.tabId) {
      localStorage.removeItem(this.constructor.LOCK_KEY)
      this.lockChannel?.postMessage({ type: "RELEASE", tabId: this.tabId })
    }
  }

  lockChat() {
    this.abortStream()
    this.locked = true
    this.element.dataset.chatState = "locked"
    if (this.hasLockTarget) this.lockTarget.hidden = false
    if (this.hasChatTarget) this.chatTarget.disableSubmitButton?.(true)
  }

  unlockChat() {
    this.locked = false
    this.element.dataset.chatState = "idle"
    if (this.hasLockTarget) this.lockTarget.hidden = true
    if (this.hasChatTarget) this.chatTarget.disableSubmitButton?.(false)
  }

  takeOver() {
    this.claimLock()
    this.chatTarget?.focusInput?.()
  }

  readLock() {
    try {
      return JSON.parse(localStorage.getItem(this.constructor.LOCK_KEY) || "null")
    } catch {
      return null
    }
  }

  writeLock() {
    localStorage.setItem(
      this.constructor.LOCK_KEY,
      JSON.stringify({ tabId: this.tabId, ts: Date.now() })
    )
  }

  lockIsFresh(stored) {
    return stored?.ts && Date.now() - stored.ts < this.constructor.LOCK_STALE_MS
  }

  sanitizeAnswer(text) {
    return String(text || "")
      .replace(/\[([^\]]+)\]\((?:https?:\/\/|\/companies\/)[^)]+\)/g, "$1")
      .replace(/https?:\/\/\S+/g, "")
      .replace(/\/companies\/[0-9a-f-]{36}\S*/gi, "")
      .replace(/\s{2,}/g, " ")
      .trim()
  }

  showError(message) {
    const translated = translate(message)
    this.sessionError = translated
    if (!this.hasErrorTarget) return
    this.errorTarget.hidden = false
    this.errorTarget.textContent = translated
  }

  clearError() {
    this.sessionError = null
    if (!this.hasErrorTarget) return
    this.errorTarget.hidden = true
    this.errorTarget.textContent = ""
  }
}
