import { Controller } from "@hotwired/stimulus"

// Depends on BE: PrivacyCentersController#restore_account (GET
// /privacy_center/restore_account shell + .json token state, no auth) +
// #restore_account_perform (POST same path, { token } cancels the purge).
// Restore-only page reached from the emailed restore link: loading the page
// never mutates anything (email scanners prefetch links), the account is
// restored only when the user presses the button.
export default class PrivacyCenters_RestoreAccountController extends Controller {
  /** @type {{ valid?: boolean, reason?: string | null, purge_at?: string, grace_period_days?: number } | null} */
  state = null

  token() {
    return new URLSearchParams(window.location.search).get("token") || ""
  }

  async connect() {
    try {
      this.state = await fetchJson(`${Helpers.restore_account_path()}.json?token=${encodeURIComponent(this.token())}`)
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || translate("Failed to load restore account page") })
      this.state = null
    }
    this.render()
  }

  reasonText(reason) {
    switch (reason) {
      case "expired":
        return translate("This restore link has expired. Your account deletion can no longer be undone from this link.")
      case "not_restorable":
        return translate("This restore link is no longer valid. The deletion was already restored or completed.")
      default:
        return translate("This restore link is no longer valid. Check that you opened the most recent email from Skyceer, or contact support.")
    }
  }

  bodyHTML() {
    if (!this.state) {
      return `<div class="mt-6 rounded-xl border border-line bg-card p-6"><p class="text-sm text-danger">${translate("Failed to load restore account page")}</p></div>`
    }

    if (!this.state.valid) {
      return `<div class="mt-6 rounded-xl border border-line bg-card p-6"><p class="text-sm text-foreground">${escapeHtml(this.reasonText(this.state.reason))}</p></div>`
    }

    const dateText = this.state.purge_at ? Helpers.dateOnly(this.state.purge_at) : ""
    return `
      <div class="mt-6 rounded-xl border border-line bg-card p-6">
        <p class="text-sm text-muted-foreground">${translate("Your account deletion is scheduled for {date}. Restore your account now to keep it — after that date it will be permanently deleted.").replace("{date}", dateText)}</p>
        <p class="mt-3 text-sm text-muted-foreground">${translate("After restoring, sign in again with your usual email and password (or Google). Your employee and customer records were not touched.")}</p>
        <button id="restore-account-submit" type="button" data-action="click->${this.identifier}#handleRestore"
          class="mt-4 rounded-lg bg-primary hover:bg-primary/90 text-primary-foreground px-4 py-2.5 text-sm font-bold shadow-sm focus:outline-none focus:ring-2 focus:ring-primary focus:ring-offset-2 cursor-pointer">${translate("Restore my account")}</button>
      </div>
    `
  }

  render() {
    this.element.innerHTML = `
      <div class="min-h-screen bg-background">
        <div class="mx-auto w-full max-w-2xl px-4 py-10 md:py-14">
          <h1 class="text-2xl font-bold text-foreground">${translate("Restore your Skyceer account")}</h1>
          ${this.bodyHTML()}
          <a class="mt-6 inline-block text-sm font-medium text-primary hover:underline cursor-pointer" href="${Helpers.sign_in_path()}">${translate("Back to sign in")}</a>
        </div>
      </div>
    `
  }

  async handleRestore() {
    try {
      const response = await fetchJson(Helpers.restore_account_path(), {
        method: "POST",
        body: { token: this.token() }
      })
      toast({ type: "success", message: response.message || translate("Your Skyceer account has been restored.") })
      Helpers.clearClientCache()
      window.location.href = Helpers.sign_in_path()
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || translate("Failed to restore account") })
    }
  }
}
