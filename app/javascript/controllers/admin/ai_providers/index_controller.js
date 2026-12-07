import Admin_LayoutController from "controllers/admin/layout_controller"

// Depends on BE: Admin::AiProvidersController#index, #check
export default class Admin_AiProviders_IndexController extends Admin_LayoutController {
  /** @type {Array} */ providers = []
  /** @type {Object|null} */ chatbot = null
  /** @type {Object} */ checking = {}
  /** @type {string|null} */ loadError = null
  /** @type {number|null} */ syncPollTimer = null

  async connect() {
    super.connect()

    try {
      const response = await fetchJson(`${pathname()}.json`)
      this.providers = response.providers || []
      this.chatbot = response.chatbot || null
    } catch (error) {
      this.loadError = error.errors?.join(", ") || error.message
      toast({ type: "error", message: translate("Could not load AI providers.") })
    }

    poll(() => {
      if (this.hasContentTarget) {
        this.renderContent()
        return true
      }
      return false
    })
  }

  disconnect() {
    this.stopSyncPolling()
    super.disconnect?.()
  }

  contentHTML() {
    return `
      <div class="p-6 space-y-4">
        <div>
          <h2 class="text-base font-bold text-foreground">${translate("AI Providers")}</h2>
          <p class="mt-1 text-sm text-muted-foreground">${translate("Third-party AI services used by the product. Keys are managed outside this page; it only checks them.")}</p>
        </div>

        ${this.loadError
          ? `<div class="rounded-lg border border-danger/30 bg-danger/10 p-4 text-sm text-danger">${escapeHtml(this.loadError)}</div>`
          : ""}

        ${this.chatbotCardHTML()}

        ${this.providers.length === 0 && !this.loadError
          ? `<div class="rounded-xl border border-line bg-card p-6 text-sm text-muted-foreground">${translate("No AI providers available.")}</div>`
          : this.providers.map((provider) => this.providerCardHTML(provider)).join("")}
      </div>
    `
  }

  chatbotCardHTML() {
    if (!this.chatbot) return ""

    const store = this.chatbot.store || { status: "pending" }
    const configured = this.chatbot.configured === true
    const syncing = store.status === "syncing"
    const staleSync = store.stale_sync === true
    const disabled = !configured || (syncing && !staleSync)
    const documents = Number(store.documents_count || 0)
    const lastSynced = store.last_synced_at
      ? `${Helpers.utcTime(store.last_synced_at)} (UTC)`
      : translate("Never")
    const status = this.chatbotStatusLabel(store)

    return `
      <div class="bg-card rounded-xl border border-line">
        <div class="flex items-center justify-between gap-3 px-6 py-4 border-b border-line">
          <div class="flex items-center gap-3 min-w-0">
            <div class="w-10 h-10 rounded-lg bg-primary/10 flex items-center justify-center shrink-0">
              <span class="material-symbols-outlined text-primary text-[22px]!">menu_book</span>
            </div>
            <div class="min-w-0">
              <h3 class="text-base font-bold text-foreground truncate">${translate("Product chatbot")}</h3>
              <p class="text-xs text-muted-foreground truncate">${escapeHtml(this.chatbot.label || "")} · ${escapeHtml(this.chatbot.model || "")}</p>
            </div>
          </div>
          ${status}
        </div>

        <div class="p-6 space-y-4">
          <p class="text-sm text-muted-foreground">${translate("The assistant answers from the chatbot guide. Sync uploads new and changed files to Google Gemini; unchanged files are skipped.")}</p>

          <dl class="grid grid-cols-1 sm:grid-cols-3 gap-3">
            ${this.detailRowHTML("Documents", documents.toLocaleString())}
            ${this.detailRowHTML("Last synced", lastSynced)}
            ${this.detailRowHTML("Corpus version", store.corpus_version == null ? "—" : String(store.corpus_version))}
          </dl>

          ${store.stale
            ? `<p class="text-sm text-warning">${translate("The guide changed since the last sync. Sync to update the answers.")}</p>`
            : ""}
          ${syncing && staleSync
            ? `<p class="text-sm text-warning">${translate("The last sync stopped responding. You can start it again.")}</p>`
            : ""}
          ${store.status === "failed" && store.error_message
            ? `<p class="text-sm text-danger">${escapeHtml(store.error_message)}</p>`
            : ""}
          ${!configured
            ? `<p class="text-sm text-muted-foreground">${translate("Configure the Gemini API key before syncing the chatbot guide.")}</p>`
            : ""}

          <div class="flex flex-wrap items-center gap-3">
            <button type="button"
              data-action="click->${this.identifier}#syncKnowledge"
              ${disabled ? "disabled" : ""}
              class="inline-flex items-center gap-2 px-4 py-2 bg-primary hover:bg-primary/90 text-primary-foreground rounded-lg font-medium text-sm cursor-pointer disabled:opacity-50 disabled:cursor-not-allowed">
              <span class="material-symbols-outlined text-[18px]!">${syncing ? "progress_activity" : "sync"}</span>
              ${syncing ? translate("Syncing…") : translate("Sync knowledge base")}
            </button>
            <span class="text-xs text-muted-foreground">${translate("Only the chatbot guide is uploaded; no company records are sent.")}</span>
          </div>
        </div>
      </div>
    `
  }

  chatbotStatusLabel(store) {
    const status = store.status || "pending"
    const labels = {
      pending: translate("Not uploaded yet"),
      syncing: translate("Syncing…"),
      ready: translate("Ready"),
      failed: translate("Failed")
    }
    const classes = {
      pending: "bg-muted text-muted-foreground",
      syncing: "bg-info/10 text-info",
      ready: "bg-success/10 text-success",
      failed: "bg-danger/10 text-danger"
    }
    return `<span class="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-medium ${classes[status] || classes.pending}">${labels[status] || escapeHtml(status)}</span>`
  }

  async syncKnowledge() {
    if (!this.chatbot) return

    try {
      const response = await fetchJson(
        Helpers.sync_knowledge_admin_ai_provider_path(this.chatbot.provider),
        { method: "POST" }
      )
      this.chatbot.store = {
        ...(this.chatbot.store || {}),
        status: "syncing",
        stale_sync: false,
        error_message: null
      }
      this.renderContent()
      this.startSyncPolling()

      toast({ type: "success", message: response.message || translate("Knowledge sync started.") })
    } catch (error) {
      const detail = error.errors?.join(", ") || error.message
      toast({
        type: "error",
        message: `${translate("Could not start the knowledge sync.")}${detail ? `: ${detail}` : ""}`
      })
    }
  }

  startSyncPolling() {
    if (this.syncPollTimer) return

    const pollStatus = async () => {
      try {
        const response = await fetchJson(
          Helpers.knowledge_status_admin_ai_provider_path(this.chatbot.provider)
        )
        this.chatbot = response.chatbot
        this.renderContent()

        if (["ready", "failed"].includes(this.chatbot.store?.status)) {
          this.stopSyncPolling()
        }
      } catch (error) {
        this.stopSyncPolling()
      }
    }

    this.syncPollTimer = window.setInterval(pollStatus, 3000)
  }

  stopSyncPolling() {
    if (!this.syncPollTimer) return
    window.clearInterval(this.syncPollTimer)
    this.syncPollTimer = null
  }

  providerCardHTML(provider) {
    const configured = provider.configured === true
    const checked = provider.valid !== null && provider.valid !== undefined
    const isChecking = this.checking[provider.key] === true

    return `
      <div class="bg-card rounded-xl border border-line">
        <div class="flex items-center justify-between gap-3 px-6 py-4 border-b border-line">
          <div class="flex items-center gap-3 min-w-0">
            <div class="w-10 h-10 rounded-lg bg-primary/10 flex items-center justify-center shrink-0">
              <span class="material-symbols-outlined text-primary text-[22px]!">smart_toy</span>
            </div>
            <div class="min-w-0">
              <h3 class="text-base font-bold text-foreground truncate">${escapeHtml(provider.label)}</h3>
              <p class="font-mono text-xs text-muted-foreground truncate">${escapeHtml(provider.key)}</p>
            </div>
          </div>
          ${this.statusBadgeHTML(provider)}
        </div>

        <div class="p-6 space-y-4">
          <dl class="grid grid-cols-1 sm:grid-cols-2 gap-3">
            ${this.detailRowHTML(
              "API key",
              configured ? `•••• ${escapeHtml(provider.key_fingerprint || "")}` : translate("Not set"),
              true
            )}
            ${this.detailRowHTML("Default model", escapeHtml(provider.default_model))}
            ${this.detailRowHTML("Endpoint", escapeHtml(provider.base_url), true)}
          </dl>

          ${checked && provider.valid && provider.default_model_available === false
            ? `<p class="text-sm text-warning">${translate("The configured key does not list the default model.")}</p>`
            : ""}

          <div class="flex flex-wrap items-center gap-3">
            <button type="button"
              data-action="click->${this.identifier}#checkProvider"
              data-provider-key="${escapeHtml(provider.key)}"
              ${!configured || isChecking ? "disabled" : ""}
              class="inline-flex items-center gap-2 px-4 py-2 bg-primary hover:bg-primary/90 text-primary-foreground rounded-lg font-medium text-sm cursor-pointer disabled:opacity-50 disabled:cursor-not-allowed">
              <span class="material-symbols-outlined text-[18px]!">${isChecking ? "progress_activity" : "cable"}</span>
              ${isChecking ? translate("Checking...") : translate("Check connection")}
            </button>
            ${checked && provider.checked_at
              ? `<span class="text-xs text-muted-foreground">${translate("Checked")}: ${Helpers.utcTime(provider.checked_at)} (UTC)</span>`
              : ""}
          </div>

          ${checked && provider.valid === false && provider.message
            ? `<p class="text-sm text-danger">${escapeHtml(provider.message)}</p>`
            : ""}

          ${!configured
            ? `<div class="rounded-lg border border-line bg-muted/40 p-4 space-y-1">
                 <p class="text-sm text-foreground">${translate("No Gemini API key is configured. Add GEMINI_API_KEY to the environment or the gemini_api_key credential, then restart the app.")}</p>
                 <p class="text-xs text-muted-foreground">${translate("This page never displays the key.")}</p>
               </div>`
            : ""}

          ${checked && provider.valid ? this.modelsHTML(provider) : ""}

          <p class="text-xs text-muted-foreground">${translate("The Gemini API does not expose quota or billing for an API key. Use Google AI Studio to review usage and limits.")}</p>
        </div>
      </div>
    `
  }

  detailRowHTML(label, value, mono = false) {
    return `
      <div class="rounded-lg border border-line px-3 py-2 min-w-0">
        <dt class="text-[10px] font-bold text-muted-foreground uppercase">${translate(label)}</dt>
        <dd class="mt-0.5 text-sm text-foreground ${mono ? "font-mono" : ""} break-all">${value}</dd>
      </div>
    `
  }

  statusBadgeHTML(provider) {
    if (!provider.configured) {
      return `<span class="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-medium bg-muted text-muted-foreground">${translate("Not configured")}</span>`
    }

    if (provider.valid === true) {
      return `<span class="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-medium bg-success/10 text-success">${translate("Connected")}</span>`
    }

    if (provider.valid === false) {
      return `<span class="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-medium bg-danger/10 text-danger">${translate("Key rejected")}</span>`
    }

    return `<span class="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-medium bg-muted text-muted-foreground">${translate("Not checked")}</span>`
  }

  modelsHTML(provider) {
    const models = provider.models || []

    if (models.length === 0) {
      return `<p class="text-sm text-muted-foreground">${translate("No models returned.")}</p>`
    }

    return `
      <details class="rounded-lg border border-line">
        <summary class="cursor-pointer px-4 py-3 text-sm font-medium text-foreground">
          ${translate("Models available")} (${models.length})
        </summary>
        <div class="overflow-x-auto border-t border-line">
          <table class="w-full text-sm">
            <thead class="bg-muted/50">
              <tr>
                <th class="px-4 py-2 text-left text-[10px] font-bold uppercase text-muted-foreground">${translate("Model")}</th>
                <th class="px-4 py-2 text-right text-[10px] font-bold uppercase text-muted-foreground">${translate("Input limit")}</th>
                <th class="px-4 py-2 text-right text-[10px] font-bold uppercase text-muted-foreground">${translate("Output limit")}</th>
              </tr>
            </thead>
            <tbody class="divide-y divide-line">
              ${models.map((model) => `
                <tr>
                  <td class="px-4 py-2">
                    <p class="font-medium text-foreground">${escapeHtml(model.name || model.id)}</p>
                    <p class="font-mono text-xs text-muted-foreground">${escapeHtml(model.id)}</p>
                  </td>
                  <td class="px-4 py-2 text-right text-muted-foreground">${Number(model.input_token_limit || 0).toLocaleString()}</td>
                  <td class="px-4 py-2 text-right text-muted-foreground">${Number(model.output_token_limit || 0).toLocaleString()}</td>
                </tr>
              `).join("")}
            </tbody>
          </table>
        </div>
      </details>
    `
  }

  async checkProvider(event) {
    const key = event.currentTarget.dataset.providerKey
    if (!key || this.checking[key]) return

    this.checking[key] = true
    this.renderContent()

    try {
      const response = await fetchJson(Helpers.check_admin_ai_provider_path(key), { method: "POST" })
      const index = this.providers.findIndex((provider) => provider.key === key)
      if (index >= 0) this.providers[index] = response.provider

      toast({
        type: response.provider.valid ? "success" : "error",
        message: response.provider.message || translate("Checked")
      })
    } catch (error) {
      const detail = error.errors?.join(", ") || error.message
      toast({
        type: "error",
        message: `${translate("Could not check the provider.")}${detail ? `: ${detail}` : ""}`
      })
    } finally {
      delete this.checking[key]
      this.renderContent()
    }
  }
}
