import { Controller } from "@hotwired/stimulus"
import { legalContent, legalPageHTML } from "controllers/helpers/legal_content"
import { currentLanguageCode } from "controllers/helpers/language_helpers"

// Depends on BE: LegalController#privacy (GET /privacy shell).
// Privacy Policy page — renders its content client-side (Shell-First) from
// the EN/VI legal content module.
export default class Legal_PrivacyController extends Controller {
  connect() {
    const locale = currentLanguageCode()
    this.element.innerHTML = legalPageHTML(
      legalContent(locale, "privacy"),
      legalContent(locale, "terms"),
      "/terms",
      translate("Sign In")
    )
  }
}
