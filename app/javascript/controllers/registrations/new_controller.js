import { Controller } from "@hotwired/stimulus"

// Depends on BE: RegistrationsController#new (GET /sign_up shell) + #create (POST /sign_up).
// Sign-up page — renders its form client-side (Shell-First), ported from the
// former home sign-up modal so the homepage can stay fully static HTML.
export default class Registrations_NewController extends Controller {
  connect() {
    this.element.innerHTML = this.pageHTML()
    this.prefillEmail()
    this.prefillReferral()
    this.guardPolicyAcceptance()
  }

  // Mirror the server rule before native submit: both policy boxes must be
  // ticked, otherwise toast + focus instead of a round-trip that loses the form.
  guardPolicyAcceptance() {
    const form = this.element.querySelector('form[role="sign-up-form"]')
    form?.addEventListener("submit", (event) => {
      const terms = this.element.querySelector("#terms-accepted")
      const privacy = this.element.querySelector("#privacy-accepted")
      const firstInvalid = !terms?.checked ? terms : (!privacy?.checked ? privacy : null)
      if (firstInvalid) {
        event.preventDefault()
        toast({ type: "error", message: translate("Please accept both the Terms of Service and the Privacy Policy.") })
        firstInvalid.focus()
      }
    })
  }

  // A ref link (/sign_up?ref=CODE) locks the code in: the field is
  // read-only and the code must be submitted with the form. Removing ref
  // from the URL and reloading frees the sign-up (plain optional field).
  prefillReferral() {
    const ref = new URLSearchParams(window.location.search).get("ref")
    if (!ref) return
    const input = this.element.querySelector("#referral-code")
    if (!input) return
    input.value = ref
    input.readOnly = true
    this.element.querySelector("#referral-code-lock-note")?.classList.remove("hidden")
  }

  // Homepage final CTA links here as /sign_up?email=... — carry it over.
  prefillEmail() {
    const email = new URLSearchParams(window.location.search).get("email")
    if (!email) return
    const input = this.element.querySelector('input[name="email"]')
    if (input) input.value = email
  }

  pageHTML() {
    return `
      <div class="min-h-screen flex flex-col bg-background">
        <div class="flex-1 py-12 ">
        <div class="mx-auto w-full max-w-[480px] px-4">
          <a
            class="mb-8 flex items-center justify-center gap-2 cursor-pointer"
            href="/"
          >
            <img alt="${SYSTEM_NAME} Logo" class="h-8 w-auto object-contain" src="/icon.svg">
            <span class="text-lg font-bold tracking-tight text-foreground">${SYSTEM_NAME}</span>
          </a>
          <div class="rounded-xl bg-card p-6 shadow-2xl md:p-8 ">
            <div class="mb-8 text-center">
              <h1 class="mb-2 text-2xl font-bold text-foreground">Create your account</h1>
              <p class="text-sm text-muted-foreground">Create an account to manage your business</p>
            </div>
            <div class="flex flex-col gap-4">
              ${form({
                action: Helpers.auth_google_oauth2_path(),
                method: "POST",
                attributes: `class="w-full" data-turbo="false"`,
                html: `
                  <button type="submit"
                          class="flex w-full items-center justify-center gap-3 rounded-lg border border-line bg-card px-4 py-2.5 text-sm font-medium text-foreground transition-colors hover:bg-background cursor-pointer ">
                    <svg class="h-5 w-5" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                      <path d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z" fill="#4285F4"></path>
                      <path d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z" fill="#34A853"></path>
                      <path d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.07H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.93l2.85-2.22.81-.62z" fill="#FBBC05"></path>
                      <path d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.66 2.84c.87-2.6 3.3-4.53 6.16-4.53z" fill="#EA4335"></path>
                    </svg>
                    Sign up with Google
                  </button>
                `
              })}
              <p class="text-center text-xs text-muted-foreground">${translate("By continuing with Google, you agree to the Terms of Service and Privacy Policy.")}</p>
              <div class="relative flex items-center py-2">
                <div class="flex-grow border-t border-line"></div>
                <span class="flex-shrink-0 px-4 text-xs font-medium uppercase text-muted-foreground">Or sign up with email</span>
                <div class="flex-grow border-t border-line"></div>
              </div>
              <form
                role="sign-up-form"
                action="${Helpers.sign_up_path()}"
                method="POST"
                data-turbo="false"
                class="">
                ${Helpers.formPostSecurityTags()}
                <div class="space-y-4">
                  <div>
                    <label class="mb-1.5 block text-sm font-medium text-foreground text-left"
                      for="email">Email</label>
                    <input
                      class="block w-full rounded-lg border border-line bg-card px-3 py-2 text-foreground placeholder:text-muted-foreground focus:border-primary focus:outline-none focus:ring-1 focus:ring-primary "
                      id="email" name="email" placeholder="name@branch.com" type="email" />
                  </div>
                  <div>
                    <label class="mb-1.5 block text-sm font-medium text-foreground text-left"
                      for="password">Password</label>
                    <input
                      class="block w-full rounded-lg border border-line bg-card px-3 py-2 text-foreground placeholder:text-muted-foreground focus:border-primary focus:outline-none focus:ring-1 focus:ring-primary "
                      id="password" name="password" placeholder="••••••••" type="password" />
                  </div>
                  <div>
                    <label class="mb-1.5 block text-sm font-medium text-foreground text-left"
                      for="confirm-password">Password confirmation</label>
                    <input
                      class="block w-full rounded-lg border border-line bg-card px-3 py-2 text-foreground placeholder:text-muted-foreground focus:border-primary focus:outline-none focus:ring-1 focus:ring-primary "
                      id="confirm-password" name="password_confirmation" placeholder="••••••••" type="password" />
                  </div>
                  <div>
                    <label class="mb-1.5 block text-sm font-medium text-foreground text-left"
                      for="referral-code">${translate("Referral code")} <span class="text-muted-foreground">(${translate("(optional)")})</span></label>
                    <input
                      class="block w-full rounded-lg border border-line bg-card px-3 py-2 text-foreground placeholder:text-muted-foreground focus:border-primary focus:outline-none focus:ring-1 focus:ring-primary read-only:bg-muted"
                      id="referral-code" name="referral_code" placeholder="REF-XXXXXXXX" type="text" autocomplete="off" />
                    <p id="referral-code-lock-note" class="mt-1.5 hidden text-xs text-muted-foreground">${translate("Applied from your invitation link — remove ref from the address bar to sign up without a referral.")}</p>
                  </div>
                  <div class="space-y-3 pt-1">
                    <label class="flex items-start gap-3 text-sm text-foreground cursor-pointer"
                      ${tooltip(translate("Required to create your account: your service agreement with us."))}>
                      <input id="terms-accepted" name="terms_accepted" type="checkbox" value="1" class="mt-0.5">
                      <span>${translate("I have read and agree to the ")}<a class="font-medium text-primary hover:underline" href="${Helpers.terms_path()}" target="_blank" rel="noopener">${translate("Terms of Service")}</a>.</span>
                    </label>
                    <label class="flex items-start gap-3 text-sm text-foreground cursor-pointer"
                      ${tooltip(translate("Required to create your account: what data we collect and your rights."))}>
                      <input id="privacy-accepted" name="privacy_accepted" type="checkbox" value="1" class="mt-0.5">
                      <span>${translate("I have read and agree to the ")}<a class="font-medium text-primary hover:underline" href="${Helpers.privacy_path()}" target="_blank" rel="noopener">${translate("Privacy Policy")}</a>.</span>
                    </label>
                    <label class="flex items-start gap-3 text-sm text-foreground cursor-pointer"
                      ${tooltip(translate("On = We may send product news and offers by email. Off = no marketing consent. Service emails (verification, password) always arrive."))}>
                      <input id="marketing-consent" name="marketing_consent" type="checkbox" value="1" class="mt-0.5">
                      <span>${translate("Marketing emails")} <span class="text-muted-foreground">(${translate("Optional. We only send marketing messages if you turn this on.")})</span></span>
                    </label>
                  </div>
                </div>
                <button
                  class="mt-2 w-full rounded-lg bg-primary px-4 py-2.5 text-sm font-bold text-primary-foreground shadow-sm hover:bg-primary/90 focus:outline-none focus:ring-2 focus:ring-primary focus:ring-offset-2 cursor-pointer">
                  Sign Up
                </button>
              </form>
              <p class="text-center text-sm text-muted-foreground">
                <a
                  href="${Helpers.new_identity_password_reset_path()}"
                  class="font-medium text-primary hover:underline cursor-pointer">Reset your password?
                </a>
              </p>
              <p class="text-center text-sm text-muted-foreground">
                Already have an account?
                <a
                  href="/sign_in"
                  class="font-medium text-primary hover:underline cursor-pointer">Sign In
                </a>
              </p>
            </div>
          </div>
        </div>
      </div>
      <footer class="w-full border-t border-line bg-background/80">
        <div class="mx-auto max-w-7xl px-4 py-6">
          <div class="flex flex-col items-center justify-between gap-4 md:flex-row">
            <p class="text-sm text-muted-foreground">© 2025 ${SYSTEM_NAME} Technologies Inc. All rights reserved.</p>
            <div class="flex items-center gap-4">
              <a class="text-sm text-muted-foreground transition-colors hover:text-foreground " href="${Helpers.privacy_path()}">${translate("Privacy Policy")}</a>
              <a class="text-sm text-muted-foreground transition-colors hover:text-foreground " href="${Helpers.terms_path()}">${translate("Terms of Service")}</a>
            </div>
          </div>
        </div>
      </footer>
      </div>
    `
  }
}
