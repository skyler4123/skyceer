import Admin_LayoutController from "controllers/admin/layout_controller"

// Depends on BE: Admin::AiProvidersController#index, #check
export default class Admin_AiProviders_IndexController extends Admin_LayoutController {
  /** @type {Array} */ providers = []
  /** @type {Object} */ checking = {}
  /** @type {string|null} */ loadError = null

  async connect() {
    super.connect()

    try {
      const response = await fetchJson(`${pathname()}.json`)
      this.providers = response.providers || []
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

        ${this.providers.length === 0 && !this.loadError
          ? `<div class="rounded-xl border border-line bg-card p-6 text-sm text-muted-foreground">${translate("No AI providers available.")}</div>`
          : this.providers.map((provider) => this.providerCardHTML(provider)).join("")}
      </div>
    `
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
            ${this.detailRowHTML("Chat model", escapeHtml(provider.model))}
            ${this.detailRowHTML("Endpoint", escapeHtml(provider.base_url), true)}
          </dl>

          ${this.streamerHTML(provider.streamer)}
          ${this.usageHTML(provider.usage)}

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
                 <p class="text-sm text-foreground">${translate("No Gemini API key is configured. Add GEMINI_API_KEY to the environment or the gemini_api_key credential, then deploy.")}</p>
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

  streamerHTML(streamer) {
    if (!streamer) return ""

    if (streamer.reachable !== true) {
      return `
        <div class="rounded-lg border border-danger/30 bg-danger/10 p-4 space-y-1">
          <div class="flex items-center gap-2">
            <span class="material-symbols-outlined text-[18px]! text-danger">cloud_off</span>
            <h4 class="text-sm font-semibold text-danger">${translate("Streamer")}: ${translate("Unreachable")}</h4>
          </div>
          <p class="text-xs text-muted-foreground">${translate("Start the ai_stream service, then reload this page.")}</p>
        </div>
      `
    }

    const corpus = streamer.corpus || {}
    const usage = streamer.last_usage

    return `
      <div class="rounded-lg border border-line bg-muted/40 p-4 space-y-3">
        <div class="flex items-center justify-between gap-2">
          <div class="flex items-center gap-2">
            <span class="material-symbols-outlined text-[18px]! text-primary">dns</span>
            <h4 class="text-sm font-semibold text-foreground">${translate("Streamer")}</h4>
          </div>
          <span class="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-medium ${streamer.in_sync ? "bg-success/10 text-success" : "bg-warning/10 text-warning"}">
            ${streamer.in_sync ? translate("Config in sync") : translate("Config out of sync")}
          </span>
        </div>

        <p class="text-[10px] font-bold uppercase text-muted-foreground">${translate("Documentation context")}</p>
        <dl class="grid grid-cols-2 sm:grid-cols-4 gap-3">
          ${this.knowledgeStatHTML("Corpus version", corpus.version)}
          ${this.knowledgeStatHTML("Documentation files", corpus.files)}
          ${this.knowledgeStatHTML("Screens", corpus.pages)}
          ${this.knowledgeStatHTML("FAQ sets", corpus.faq)}
        </dl>

        <div class="flex flex-wrap items-center gap-x-4 gap-y-1 text-xs text-muted-foreground">
          ${streamer.config_refreshed_at
            ? `<span>${translate("Refreshed")}: ${Helpers.utcTime(streamer.config_refreshed_at)} (UTC)</span>`
            : ""}
          ${usage
            ? `<span>${translate("Last answer tokens")}: ${translate("Input tokens")} ${Number(usage.input_tokens || 0).toLocaleString()} · ${translate("Output tokens")} ${Number(usage.output_tokens || 0).toLocaleString()}</span>`
            : ""}
        </div>

        ${!streamer.in_sync
          ? `<p class="text-xs text-warning">${translate("The streamer holds a different key. It refreshes on its own, or immediately with Check connection.")}</p>`
          : ""}
        ${streamer.last_error
          ? `<p class="text-xs text-danger">${escapeHtml(streamer.last_error)}</p>`
          : ""}

        <p class="text-xs text-muted-foreground">${translate("Chat answers from this documentation. It is built from the deployed docs; nothing is uploaded to the provider.")}</p>
      </div>
    `
  }

  usageHTML(usage) {
    if (!usage) return ""

    const limits = usage.limits || {}

    return `
      <div class="rounded-lg border border-line p-4 space-y-3">
        <div class="flex items-center gap-2">
          <span class="material-symbols-outlined text-[18px]! text-primary">query_stats</span>
          <h4 class="text-sm font-semibold text-foreground">${translate("Usage")}</h4>
        </div>
        <dl class="grid grid-cols-2 sm:grid-cols-4 gap-3">
          ${this.knowledgeStatHTML("Questions today (UTC)", usage.questions_today)}
          ${this.knowledgeStatHTML("Questions last 7 days", usage.questions_week)}
          ${this.knowledgeStatHTML("Per minute", limits.per_minute)}
          ${this.knowledgeStatHTML("Per employee per day", limits.per_employee_day)}
        </dl>
      </div>
    `
  }

  knowledgeStatHTML(label, value) {
    return `
      <div class="min-w-0">
        <dt class="text-[10px] font-bold text-muted-foreground uppercase">${translate(label)}</dt>
        <dd class="mt-0.5 text-sm text-foreground">${Number(value || 0).toLocaleString()}</dd>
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

      // The check also refreshes the streamer's cached config, so reload the
      // card's streamer/usage data and merge the live check result on top.
      try {
        const list = await fetchJson(`${pathname()}.json`)
        this.providers = list.providers || []
      } catch (error) {
        console.warn("AI provider reload after check failed", error)
      }

      const index = this.providers.findIndex((provider) => provider.key === key)
      if (index >= 0) this.providers[index] = { ...this.providers[index], ...response.provider }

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
