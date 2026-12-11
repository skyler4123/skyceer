import { Controller } from "@hotwired/stimulus"
import { legalContent, legalPageHTML } from "controllers/helpers/legal_content"
import { currentLanguageCode } from "controllers/helpers/language_helpers"

// Depends on BE: LegalController#terms (GET /terms shell).
// Terms of Service page — renders its content client-side (Shell-First) from
// the EN/VI legal content module.
export default class Legal_TermsController extends Controller {
  connect() {
    const locale = currentLanguageCode()
    this.element.innerHTML = legalPageHTML(
      legalContent(locale, "terms"),
      legalContent(locale, "privacy"),
      "/privacy",
      translate("Sign In")
    )
  }
}
