import Mobile_Sessions_NewController from "controllers/mobile/sessions/new_controller"

// Staff sign-in — same shell and native POST as the employee form, with staff
// copy and a link back to the employee sign-in. The backend rejects valid
// employee accounts with 422, and the post-login redirect to
// /mobile/admin/home is what tells the native shell to build the 3 admin tabs.
// Depends on BE: Mobile::Admin::SessionsController#new|create
// Endpoints: GET /mobile/admin/sign_in(.json), POST /mobile/admin/sign_in
// Docs: docs/MOBILE.md §1-§2
export default class Mobile_Admin_Sessions_NewController extends Mobile_Sessions_NewController {
  /** @returns {string} */
  formAction() { return Helpers.mobile_admin_sign_in_path() }

  /** @returns {string} */
  documentTitle() { return `Staff sign-in · ${SYSTEM_NAME}` }

  /** @returns {string} */
  portalLabel() { return translate("Staff") }

  /** @returns {string} */
  headline() { return translate("Platform staff") }

  /** @returns {string} */
  subheadline() { return translate("Sign in to the support console") }

  /** @returns {string} */
  alternateHTML() {
    return `
      <p class="mt-6 text-center text-sm text-muted-foreground">
        <a href="${Helpers.mobile_sign_in_path()}"
          class="cursor-pointer font-semibold text-primary hover:text-primary/80">
          ${translate("Employee sign-in")}
        </a>
      </p>
    `
  }
}
