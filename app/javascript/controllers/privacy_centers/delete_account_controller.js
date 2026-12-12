import { Controller } from "@hotwired/stimulus"

// Depends on BE: PrivacyCentersController#delete_account (GET
// /privacy_center/delete_account shell + .json eligibility state) +
// #destroy_account (DELETE same path, confirmation via email re-entry).
// Dedicated delete-account page: detailed EN/VN explanation of exactly what
// Skyceer deletes (the User credential layer, after the undo window) and what
// it does not (the employee/customer records that belong to the company),
// then an explicit confirmation form. Confirming schedules the purge and
// locks the account; undo happens from the emailed restore link/page.
// Nothing auto-submits; the submit button stays disabled until the
// acknowledgement is ticked and the account email matches.
export default class PrivacyCenters_DeleteAccountController extends Controller {
  /** @type {{ eligible?: boolean, reason?: string | null, email?: string, grace_period_days?: number, scheduled_purge_at?: string, linked_companies?: Array<{ company_id: string, name: string, kinds: string[] }> } | null} */
  state = null

  async connect() {
    try {
      this.state = await fetchJson(`${Helpers.delete_account_path()}.json`)
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || translate("Failed to load delete account page") })
      this.state = null
    }
    this.render()
  }

  reasonText(reason) {
    switch (reason) {
      case "company_owner":
        return translate("Company owners cannot delete their account here. Please contact Skyceer support — company deletion is handled manually by our team.")
      case "platform_staff":
        return translate("Skyceer staff accounts cannot be deleted here. These accounts are owned and managed by Skyceer.")
      case "system_account":
        return translate("This is a Skyceer system account and cannot be deleted here.")
      case "company_orders":
        return translate("This account has company billing orders. Please contact Skyceer support.")
      case "child_users":
        return translate("This account manages other logins. Please contact Skyceer support.")
      default:
        return translate("This account cannot be deleted here. Please contact Skyceer support.")
    }
  }

  linkedCompaniesHTML() {
    const companies = this.state?.linked_companies || []
    if (companies.length === 0) return ""

    const items = companies.map((company) => {
      const kinds = (company.kinds || []).map((kind) =>
        kind === "employee" ? translate("Employee record") : translate("Customer record")
      ).join(" · ")
      return `<li class="flex items-center justify-between gap-2 border-b border-line py-2 last:border-0">
        <span class="text-sm font-medium text-foreground">${escapeHtml(company.name)}</span>
        <span class="text-xs text-muted-foreground">${escapeHtml(kinds)}</span>
      </li>`
    }).join("")

    return `
      <p class="mt-4 text-sm font-medium text-foreground">${translate("Records that stay with a company:")}</p>
      <ul class="mt-2">${items}</ul>
    `
  }

  graceDays() {
    return this.state?.grace_period_days ?? 30
  }

  scheduledDateText() {
    return this.state?.scheduled_purge_at ? Helpers.dateOnly(this.state.scheduled_purge_at) : ""
  }

  deleteListHTML() {
    const items = [
      translate("Your Skyceer account and sign-in identity (name, email, phone number, avatar, password) — permanently deleted after {days} days unless you restore it.").replace("{days}", this.graceDays()),
      translate("All sessions and signed-in devices."),
      translate("Your multi-factor sign-in methods and saved profile address."),
      translate("Copies of your account in search results and server cache."),
      translate("Your login link to your employee or customer record (the record itself stays — see below).")
    ]
    return items.map((item) => `
      <li class="flex gap-2 text-sm text-foreground">
        <span class="material-symbols-outlined mt-0.5 text-base text-danger">delete</span>
        <span>${escapeHtml(item)}</span>
      </li>`).join("")
  }

  formHTML() {
    const fields = `
      <div class="space-y-3">
        <label class="flex items-start gap-3 text-sm text-foreground cursor-pointer">
          <input id="delete-account-acknowledge" name="account_erasure[acknowledge]" type="checkbox" value="1" class="mt-0.5" data-action="change->${this.identifier}#refreshSubmitState">
          <span>${translate("I understand my employee and customer records stay with my company and are not deleted by this action.")}</span>
        </label>
        <div>
          <label for="delete-account-email" class="block text-sm font-medium text-foreground">${translate("Type your account email to confirm")}</label>
          <input id="delete-account-email" name="account_erasure[email]" type="email" autocomplete="off" placeholder="${escapeHtml(translate("Your account email"))}"
            class="mt-1 w-full rounded-lg border border-line bg-background px-3 py-2 text-sm text-foreground focus:outline-none focus:ring-2 focus:ring-primary focus:ring-offset-2"
            data-action="input->${this.identifier}#refreshSubmitState">
          <p id="delete-account-hint" class="mt-1 text-xs text-muted-foreground">${translate("Enter your account email and tick the acknowledgement to enable deletion.")}</p>
        </div>
        <button id="delete-account-submit" type="submit" disabled
          class="rounded-lg bg-danger hover:bg-danger/90 text-danger-foreground px-4 py-2.5 text-sm font-bold shadow-sm focus:outline-none focus:ring-2 focus:ring-primary focus:ring-offset-2 cursor-pointer disabled:opacity-50 disabled:cursor-not-allowed">${translate("Schedule account deletion")}</button>
      </div>
    `

    return form({
      action: Helpers.delete_account_path(),
      method: "DELETE",
      attributes: `data-action="submit->${this.identifier}#handleSubmit"`,
      html: fields
    })
  }

  eligibilityHTML() {
    if (!this.state) {
      return `<div class="mt-6 rounded-xl border border-line bg-card p-6"><p class="text-sm text-danger">${translate("Failed to load delete account page")}</p></div>`
    }

    if (!this.state.eligible) {
      return `<div class="mt-6 rounded-xl border border-line bg-card p-6"><p class="text-sm text-foreground">${escapeHtml(this.reasonText(this.state.reason))}</p></div>`
    }

    return `
      <div class="mt-6 rounded-xl border border-line bg-card p-6">
        <h2 class="text-base font-bold text-foreground">${translate("What Skyceer will delete")}</h2>
        <ul class="mt-4 space-y-2">${this.deleteListHTML()}</ul>
      </div>

      <div class="mt-6 rounded-xl border border-line bg-card p-6">
        <h2 class="text-base font-bold text-foreground">${translate("What Skyceer will not delete")}</h2>
        <p class="mt-2 text-sm text-muted-foreground">${translate("Your employee record (role, schedule, attendance, payroll) and customer record (orders, contact details) belong to your company, not to your Skyceer account. Deleting your account does not end your employment or customer relationship.")}</p>
        ${this.linkedCompaniesHTML()}
        <p class="mt-3 text-sm text-muted-foreground">${translate("Contact your company (for example your manager or HR) to delete those records.")}</p>
      </div>

      <div class="mt-6 rounded-xl border border-line bg-card p-6">
        <h2 class="text-base font-bold text-foreground">${translate("Proof Skyceer keeps")}</h2>
        <p class="mt-2 text-sm text-muted-foreground">${translate("After permanent deletion we keep your consent records and a deletion receipt with opaque internal IDs only (user ID, company IDs, policy versions, dates). They contain no name, email, or contact details. Copies in backups are overwritten on the schedule in our Privacy Policy.")}</p>
      </div>

      <div class="mt-6 rounded-xl border border-line bg-card p-6">
        <h2 class="text-base font-bold text-foreground">${translate("Before you continue")}</h2>
        <ul class="mt-3 list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>${translate("Save anything you need first — scheduling deletion signs you out everywhere immediately, and you cannot sign in again unless you restore your account.")}</li>
          <li>${translate("Deletion is scheduled for {date}, {days} days from now. We email you a restore link — use it within {days} days to keep your account, and we send a reminder 7 days before deletion.").replaceAll("{days}", this.graceDays()).replace("{date}", this.scheduledDateText())}</li>
          <li>${translate("Registering again later with the same email creates a brand-new account that is not linked to your old employee or customer record. While deletion is scheduled you cannot register with this email. Your company can issue a new login for that record if it still exists.")}</li>
        </ul>
      </div>

      <div class="mt-6 rounded-xl border border-danger/40 bg-card p-6">
        ${this.formHTML()}
      </div>
    `
  }

  render() {
    this.element.innerHTML = `
      <div class="min-h-screen bg-background">
        <div class="mx-auto w-full max-w-2xl px-4 py-10 md:py-14">
          <h1 class="text-2xl font-bold text-foreground">${translate("Delete your Skyceer account")}</h1>
          <p class="mt-2 text-sm text-muted-foreground">${translate("Schedule the permanent deletion of your Skyceer sign-in account. You will be signed out everywhere immediately, and you can restore your account from the emailed link within {days} days.").replace("{days}", this.graceDays())}</p>
          ${this.eligibilityHTML()}
          <a class="mt-6 inline-block text-sm font-medium text-primary hover:underline cursor-pointer" href="${Helpers.privacy_center_path()}">${translate("Back to Privacy & Data")}</a>
        </div>
      </div>
    `
  }

  confirmationValid() {
    const acknowledge = this.element.querySelector("#delete-account-acknowledge")
    const email = this.element.querySelector("#delete-account-email")
    const emailMatches = (email?.value || "").trim().toLowerCase() === (this.state?.email || "").trim().toLowerCase()
    return { acknowledge, email, valid: Boolean(acknowledge?.checked) && emailMatches }
  }

  refreshSubmitState() {
    const submit = this.element.querySelector("#delete-account-submit")
    const hint = this.element.querySelector("#delete-account-hint")
    if (!submit) return

    const { valid } = this.confirmationValid()
    submit.disabled = !valid
    if (hint) {
      hint.textContent = valid ? "" : translate("Enter your account email and tick the acknowledgement to enable deletion.")
    }
  }

  async handleSubmit(event) {
    event.preventDefault()
    const { acknowledge, email, valid } = this.confirmationValid()
    if (!valid) {
      toast({ type: "error", message: translate("Please tick the acknowledgement and re-enter your account email.") })
      ;(acknowledge?.checked ? email : acknowledge)?.focus()
      return
    }

    try {
      const response = await fetchJson(Helpers.delete_account_path(), {
        method: "DELETE",
        body: { account_erasure: { email: email.value.trim(), acknowledge: "1" } }
      })
      toast({ type: "success", message: response.message || translate("Account deletion scheduled.") })
      Helpers.clearClientCache()
      window.location.href = Helpers.sign_in_path()
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || translate("Failed to delete account") })
    }
  }
}
