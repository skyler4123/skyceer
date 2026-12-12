import { Controller } from "@hotwired/stimulus"
import { legalPageHTML, legalStatusHTML } from "controllers/helpers/legal_content"
import { renderMarkdown } from "controllers/helpers/markdown_helpers"
import { currentLanguageCode } from "controllers/helpers/language_helpers"

// Depends on BE: LegalController#privacy (GET /privacy shell + .json Markdown document).
// Privacy Policy page — renders the Markdown served from config/legal/en|vi/privacy.md
// client-side (Shell-First).
export default class Legal_PrivacyController extends Controller {
  async connect() {
    const locale = currentLanguageCode()
    this.element.innerHTML = legalStatusHTML(translate("Loading..."))
    try {
      const doc = await fetchJson(`${Helpers.privacy_path()}.json?locale=${locale}`)
      this.element.innerHTML = legalPageHTML({
        title: escapeHtml(doc.title),
        updatedLine: `${escapeHtml(doc.effective)} · ${translate("Version")} ${escapeHtml(doc.version)}`,
        bodyHtml: renderMarkdown(doc.markdown),
        otherTitle: escapeHtml(doc.other_title),
        otherHref: Helpers.terms_path(),
        signInLabel: translate("Sign In")
      })
    } catch (error) {
      this.element.innerHTML = legalStatusHTML(translate("Failed to load this policy."))
    }
  }
}
