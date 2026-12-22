import { Controller } from "@hotwired/stimulus"

// Depends on BE: SystemReferralsController#show (GET /system_referral shell +
// .json state), #redeem (POST /system_referral/redeem), #allocate
// (POST /system_referral/allocate).
// System referral page — share my code/link, paste a code (late entry),
// view referral statistics, and allocate referral pool credits into my
// own companies. Entry is the homepage header item; no app UI links here.
export default class SystemReferrals_ShowController extends Controller {
  /** @type {any | null} */
  state = null

  async connect() {
    try {
      this.state = await fetchJson(`${Helpers.system_referral_path()}.json`)
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || translate("Failed to load referral program") })
      this.state = null
    }
    this.render()
  }

  statusText(status) {
    return status === "granted" ? translate("Granted") : translate("Pending")
  }

  dateText(value) {
    return value ? Helpers.utcTime(value) : ""
  }

  shareText() {
    const state = this.state || {}
    return translate("Join me on {system} — sign up with my link and we both get {credits} promo credits: {link}")
      .replace("{system}", SYSTEM_NAME)
      .replace("{credits}", Number(state.referrer_credits || 0).toLocaleString())
      .replace("{link}", state.share_link || "")
  }

  async copyText(event) {
    const text = event.currentTarget.dataset.copyText || ""
    try {
      await navigator.clipboard.writeText(text)
      toast({ type: "success", message: translate("Copied to clipboard") })
    } catch (error) {
      toast({ type: "error", message: translate("Could not copy — copy it manually.") })
    }
  }

  async handleRedeem(event) {
    event.preventDefault()
    const input = this.element.querySelector("#referral-code-input")
    const code = input?.value?.trim() || ""
    if (!code) {
      toast({ type: "error", message: translate("Enter a referral code.") })
      input?.focus()
      return
    }

    try {
      const data = await fetchJson(Helpers.redeem_system_referral_path(), {
        method: "POST",
        body: { code }
      })
      toast({ type: "success", message: data.message || translate("Referral code applied") })
      this.state = data.state
      this.render()
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || translate("Failed to use referral code") })
    }
  }

  async handleAllocate(event) {
    event.preventDefault()
    const form = event.target
    const companyId = form.dataset.companyId
    const input = form.querySelector(`#allocate-amount-${companyId}`)
    const amount = Number(input?.value)
    const available = Number(this.state?.available_credits || 0)

    if (!Number.isInteger(amount) || amount <= 0) {
      toast({ type: "error", message: translate("Enter an amount greater than zero.") })
      input?.focus()
      return
    }
    if (amount > available) {
      toast({ type: "error", message: translate("Amount exceeds your available referral credits.") })
      input?.focus()
      return
    }

    try {
      const data = await fetchJson(Helpers.allocate_system_referral_path(), {
        method: "POST",
        body: { company_id: companyId, amount }
      })
      toast({ type: "success", message: data.message || translate("Referral credits allocated") })
      this.state = data.state
      this.render()
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || translate("Failed to allocate referral credits") })
    }
  }

  statCard(label, value) {
    return `
      <div class="rounded-xl border border-line bg-card p-4">
        <p class="text-sm text-muted-foreground">${label}</p>
        <p class="mt-1 text-2xl font-bold text-foreground">${value}</p>
      </div>
    `
  }

  render() {
    const state = this.state || {}
    const stats = state.stats || {}
    const companies = state.companies || []
    const referrals = state.referrals || []
    const allocations = state.allocations || []

    this.element.innerHTML = `
      <div class="min-h-screen bg-background">
        <div class="mx-auto w-full max-w-3xl px-4 py-10 md:py-14">
          <h1 class="text-2xl font-bold text-foreground">${translate("Referral")}</h1>
          <p class="mt-2 text-sm text-muted-foreground">${translate("Invite another business owner and you both earn promo credits. Credits land in your referral pool after they start their company, then you choose which of your companies receives them.")}</p>

          <div class="mt-6 grid grid-cols-2 gap-3 md:grid-cols-3">
            ${this.statCard(translate("People invited"), stats.invited_count || 0)}
            ${this.statCard(translate("Pending"), `${stats.pending_count || 0} · ${(stats.pending_credits || 0).toLocaleString()}`)}
            ${this.statCard(translate("Rewarded"), stats.granted_count || 0)}
            ${this.statCard(translate("Credits in your pool"), (state.available_credits || 0).toLocaleString())}
            ${this.statCard(translate("Allocated to companies"), (state.allocated_credits || 0).toLocaleString())}
            ${this.statCard(translate("Total earned"), (state.earned_credits || 0).toLocaleString())}
          </div>

          <div class="mt-6 rounded-xl border border-line bg-card p-6">
            <h2 class="text-base font-bold text-foreground">${translate("Your referral code")}</h2>
            <p class="mt-1 text-sm text-muted-foreground">${translate("Share this code or link. When a friend signs up with it and starts their company, you both earn promo credits.")}</p>
            <div class="mt-4 flex flex-wrap items-center gap-3">
              <span class="rounded-lg border border-line bg-muted px-4 py-2 font-mono text-lg font-bold text-foreground">${state.code || "—"}</span>
              <button type="button" class="rounded-lg bg-primary px-4 py-2 text-sm font-bold text-primary-foreground cursor-pointer" data-action="click->${this.identifier}#copyText" data-copy-text="${state.code || ""}">${translate("Copy code")}</button>
              <button type="button" class="rounded-lg border border-line bg-card px-4 py-2 text-sm font-medium text-foreground cursor-pointer" data-action="click->${this.identifier}#copyText" data-copy-text="${this.shareText()}">${translate("Copy invite link")}</button>
            </div>
            <p class="mt-3 break-all text-xs text-muted-foreground">${state.share_link || ""}</p>
          </div>

          ${state.redeemed ? `
            <div class="mt-6 rounded-xl border border-line bg-card p-6">
              <h2 class="text-base font-bold text-foreground">${translate("You joined with a referral code")}</h2>
              <p class="mt-1 text-sm text-muted-foreground">${this.statusText(state.my_redemption?.status)} · ${(state.my_redemption?.credits || 0).toLocaleString()} ${translate("credits")} · ${this.dateText(state.my_redemption?.granted_at || state.my_redemption?.created_at)}</p>
            </div>
          ` : `
            <div class="mt-6 rounded-xl border border-line bg-card p-6">
              <h2 class="text-base font-bold text-foreground">${translate("Use a referral code")}</h2>
              <p class="mt-1 text-sm text-muted-foreground">${translate("Have a code from another owner? Enter it once — you both earn promo credits once your company is running.")}</p>
              <form data-action="submit->${this.identifier}#handleRedeem" class="mt-4 flex flex-wrap gap-3">
                <input id="referral-code-input" type="text" placeholder="${translate("Referral code")}" autocomplete="off"
                  class="rounded-lg border border-line bg-card px-3 py-2 text-foreground placeholder:text-muted-foreground focus:border-primary focus:outline-none focus:ring-1 focus:ring-primary">
                <button type="submit" class="rounded-lg bg-primary px-4 py-2 text-sm font-bold text-primary-foreground cursor-pointer">${translate("Use referral code")}</button>
              </form>
            </div>
          `}

          <div class="mt-6 rounded-xl border border-line bg-card p-6">
            <h2 class="text-base font-bold text-foreground">${translate("Allocate your referral credits")}</h2>
            <p class="mt-1 text-sm text-muted-foreground">${translate("Available in your pool:")} <strong class="text-foreground">${(state.available_credits || 0).toLocaleString()}</strong> ${translate("credits")}</p>
            <div class="mt-4 space-y-3">
              ${companies.length ? companies.map((company) => `
                <form data-action="submit->${this.identifier}#handleAllocate" data-company-id="${company.id}" class="flex flex-wrap items-center gap-3 rounded-lg border border-line bg-muted p-3">
                  <span class="min-w-40 flex-1 text-sm font-medium text-foreground">${company.name}</span>
                  <span class="text-xs text-muted-foreground">${(company.credit_balance || 0).toLocaleString()} ${translate("credits")}</span>
                  <input id="allocate-amount-${company.id}" type="number" step="1" placeholder="${translate("Amount")}"
                    class="w-36 rounded-lg border border-line bg-card px-3 py-2 text-foreground placeholder:text-muted-foreground focus:border-primary focus:outline-none focus:ring-1 focus:ring-primary">
                  <button type="submit" class="rounded-lg bg-primary px-4 py-2 text-sm font-bold text-primary-foreground cursor-pointer">${translate("Allocate")}</button>
                </form>
              `).join("") : `<p class="text-sm text-muted-foreground">${translate("You have no company yet. Create a company first, then allocate credits to it.")}</p>`}
            </div>
          </div>

          <div class="mt-6 rounded-xl border border-line bg-card p-6">
            <h2 class="text-base font-bold text-foreground">${translate("Your referrals")}</h2>
            <div class="mt-3 space-y-2">
              ${referrals.length ? referrals.map((r) => `
                <div class="flex flex-wrap items-center gap-2 rounded-lg border border-line bg-muted px-3 py-2 text-sm">
                  <span class="font-medium text-foreground">${r.role === "referrer" ? translate("You invited") : translate("You were invited")}</span>
                  <span class="text-muted-foreground">${this.dateText(r.created_at)}</span>
                  <span class="text-muted-foreground">${Number(r.credits || 0).toLocaleString()} ${translate("credits")}</span>
                  <span class="rounded-full border border-line bg-card px-2 py-0.5 text-xs font-medium text-foreground">${this.statusText(r.status)}</span>
                </div>
              `).join("") : `<p class="text-sm text-muted-foreground">${translate("No referrals yet.")}</p>`}
            </div>
            <h3 class="mt-5 text-sm font-bold text-foreground">${translate("Allocations")}</h3>
            <div class="mt-3 space-y-2">
              ${allocations.length ? allocations.map((a) => `
                <div class="flex flex-wrap items-center gap-2 rounded-lg border border-line bg-muted px-3 py-2 text-sm">
                  <span class="font-medium text-foreground">${a.company_name}</span>
                  <span class="text-muted-foreground">${this.dateText(a.created_at)}</span>
                  <span class="text-muted-foreground">${Number(a.credits || 0).toLocaleString()} ${translate("credits")}</span>
                </div>
              `).join("") : `<p class="text-sm text-muted-foreground">${translate("No allocations yet.")}</p>`}
            </div>
          </div>

          <a class="mt-6 inline-block text-sm font-medium text-primary hover:underline cursor-pointer" href="/">${translate("Continue")}</a>
        </div>
      </div>
    `
  }
}
