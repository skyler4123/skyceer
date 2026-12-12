import { Controller } from "@hotwired/stimulus"

// Depends on BE: PrivacyCentersController#show (GET /privacy_center shell +
// .json state) + #update (PATCH /privacy_center consent events).
// Privacy Center — current policy versions, required re-acceptance, and the
// optional marketing consent toggle (explicit Save, never auto-submits).
export default class PrivacyCenters_ShowController extends Controller {
  /** @type {any | null} */
  state = null

  async connect() {
    try {
      this.state = await fetchJson(`${Helpers.privacy_center_path()}.json`)
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || translate("Failed to load privacy settings") })
      this.state = null
    }
    this.render()
  }

  statusText(consent, grantedLabel) {
    if (!consent) return translate("Not granted")
    if (consent.accepted) return `${translate("Accepted")} · ${consent.version || ""}${consent.at ? ` · ${Helpers.utcTime(consent.at)}` : ""}`
    if (consent.granted) return translate("Granted")
    if (consent.version) return translate("Withdrawn")
    return translate(grantedLabel)
  }

  render() {
    const state = this.state || {}
    const consents = state.consents || {}
    const marketingGranted = Boolean(consents.marketing?.granted)

    this.element.innerHTML = `
      <div class="min-h-screen bg-background">
        <div class="mx-auto w-full max-w-2xl px-4 py-10 md:py-14">
          <h1 class="text-2xl font-bold text-foreground">${translate("Privacy & Data")}</h1>
          <p class="mt-2 text-sm text-muted-foreground">${translate("Review the current Terms of Service and Privacy Policy, and manage your marketing consent.")}</p>

          ${state.pending_reacceptance ? `
            <div class="mt-6 rounded-xl border border-line bg-card p-6">
              <p class="text-sm font-bold text-danger">${translate("Action needed: please accept the current policies to continue.")}</p>
              <form data-action="submit->${this.identifier}#acceptPolicies" class="mt-4 space-y-3">
                <label class="flex items-start gap-3 text-sm text-foreground cursor-pointer">
                  <input id="terms-accepted" name="terms_accepted" type="checkbox" value="1" class="mt-0.5">
                  <span>${translate("I accept the Terms of Service")} (<a class="text-primary hover:underline" href="${Helpers.terms_path()}" target="_blank" rel="noopener">${translate("Terms of Service")}</a>)</span>
                </label>
                <label class="flex items-start gap-3 text-sm text-foreground cursor-pointer">
                  <input id="privacy-accepted" name="privacy_accepted" type="checkbox" value="1" class="mt-0.5">
                  <span>${translate("I accept the Privacy Policy")} (<a class="text-primary hover:underline" href="${Helpers.privacy_path()}" target="_blank" rel="noopener">${translate("Privacy Policy")}</a>)</span>
                </label>
                <button type="submit" class="rounded-lg bg-primary px-4 py-2.5 text-sm font-bold text-primary-foreground shadow-sm hover:bg-primary/90 focus:outline-none focus:ring-2 focus:ring-primary focus:ring-offset-2 cursor-pointer">${translate("Accept policies")}</button>
              </form>
            </div>
          ` : ""}

          <div class="mt-6 rounded-xl border border-line bg-card p-6">
            <h2 class="text-base font-bold text-foreground">${translate("Privacy and consent")}</h2>
            <div class="mt-4 space-y-4">
              <div class="flex flex-wrap items-center justify-between gap-2 border-b border-line pb-3">
                <div>
                  <p class="text-sm font-medium text-foreground">${translate("Terms of Service")} <span class="text-muted-foreground">v${state.terms_version || ""}</span></p>
                  <p class="text-xs text-muted-foreground">${this.statusText(consents.terms_of_service, "Not accepted yet")}</p>
                </div>
                <a class="text-sm font-medium text-primary hover:underline cursor-pointer" href="${Helpers.terms_path()}">${translate("Terms of Service")}</a>
              </div>
              <div class="flex flex-wrap items-center justify-between gap-2 border-b border-line pb-3">
                <div>
                  <p class="text-sm font-medium text-foreground">${translate("Privacy Policy")} <span class="text-muted-foreground">v${state.privacy_version || ""}</span></p>
                  <p class="text-xs text-muted-foreground">${this.statusText(consents.privacy_policy, "Not accepted yet")}</p>
                </div>
                <a class="text-sm font-medium text-primary hover:underline cursor-pointer" href="${Helpers.privacy_path()}">${translate("Privacy Policy")}</a>
              </div>
              <form data-action="submit->${this.identifier}#savePreferences" class="space-y-3">
                <label class="flex items-start gap-3 cursor-pointer"
                  ${tooltip(translate("On = Skyceer may send product news and offers by email. Off = no marketing consent. Service emails (verification, password) always arrive."))}>
                  <input id="marketing-consent" name="marketing_consent" type="checkbox" value="1" class="mt-0.5" ${marketingGranted ? "checked" : ""}>
                  <span>
                    <span class="block text-sm font-medium text-foreground">${translate("Marketing emails")}</span>
                    <span class="block text-xs text-muted-foreground">${translate("Optional. We only send marketing messages if you turn this on.")}</span>
                    <span class="mt-1 block text-xs text-muted-foreground">${this.statusText(consents.marketing, "Not granted")}</span>
                  </span>
                </label>
                <button type="submit" class="rounded-lg bg-primary px-4 py-2.5 text-sm font-bold text-primary-foreground shadow-sm hover:bg-primary/90 focus:outline-none focus:ring-2 focus:ring-primary focus:ring-offset-2 cursor-pointer">${translate("Save preferences")}</button>
              </form>
            </div>
          </div>

          <div class="mt-6 rounded-xl border border-danger/40 bg-card p-6">
            <h2 class="text-base font-bold text-foreground">${translate("Delete account")}</h2>
            <p class="mt-2 text-sm text-muted-foreground">${translate("Schedule the deletion of your Skyceer sign-in account. You can restore it from the emailed link within {days} days; your employee and customer records stay with your company.").replace("{days}", state.grace_period_days ?? 30)}</p>
            <a class="mt-3 inline-block text-sm font-bold text-danger hover:underline cursor-pointer" href="${Helpers.delete_account_path()}">${translate("Delete your Skyceer account")}</a>
          </div>

          <a class="mt-6 inline-block text-sm font-medium text-primary hover:underline cursor-pointer" href="/">${translate("Continue to Skyceer")}</a>
        </div>
      </div>
    `
  }

  async acceptPolicies(event) {
    event.preventDefault()
    const terms = this.element.querySelector("#terms-accepted")
    const privacy = this.element.querySelector("#privacy-accepted")
    const firstInvalid = !terms?.checked ? terms : (!privacy?.checked ? privacy : null)
    if (firstInvalid) {
      toast({ type: "error", message: translate("Please accept both the Terms of Service and the Privacy Policy.") })
      firstInvalid.focus()
      return
    }

    try {
      this.state = await fetchJson(Helpers.privacy_center_path(), {
        method: "PATCH",
        body: { accept_policies: "1", terms_accepted: "1", privacy_accepted: "1" }
      })
      // Leave for the homepage instead of staying with a toast: the sign-in
      // gate's red flash alert lives in the layout, which an in-place render
      // cannot clear. A full navigation drops it.
      if (!this.state.pending_reacceptance) window.location.href = Helpers.root_path()
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || translate("Failed to save") })
    }
  }

  async savePreferences(event) {
    event.preventDefault()
    const marketing = this.element.querySelector("#marketing-consent")

    try {
      this.state = await fetchJson(Helpers.privacy_center_path(), {
        method: "PATCH",
        body: { marketing_consent: marketing?.checked ? "1" : "0" }
      })
      toast({ type: "success", message: this.state.message || translate("Preferences saved") })
      this.render()
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || translate("Failed to save") })
    }
  }
}
