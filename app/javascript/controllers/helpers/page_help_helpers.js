// Page Help — the info icon rendered after a page title and the panel behind
// it. Copy lives in controllers/page_help/content.js. The panel opens on click
// through the shared popover controller (template source, Esc, focus return).
// Long explanations belong in the FAQ; the panel links there.
// See docs/PAGE_HELP.md.
import { registerDictionary } from "controllers/helpers/dictionary"
import { translate, escapeHtml, popover } from "controllers/helpers/ui_helpers"
import { currentCompany } from "controllers/helpers/auth_helpers"
import { PAGE_HELP } from "controllers/page_help/content"

const registeredKeys = new Set()

// Page copy is authored as { en, vi } and registered as a page-scoped
// dictionary, so the global dictionary stays free of per-page strings.
const buildPageHelpDictionary = (entry) => {
  const entries = {}

  const add = (value) => {
    if (!value?.en) return
    entries[value.en] = { vi: value.vi || value.en }
  }

  const how = entry.how || []
  const links = entry.links || []

  add(entry.purpose)
  how.forEach(add)
  links.forEach((link) => add(link.label))

  return entries
}

const panelHTML = (entry) => `
  <div class="w-[360px] max-w-[calc(100vw-32px)] p-4">
    <p class="text-sm leading-relaxed text-foreground">${translate(entry.purpose.en)}</p>

    <div class="mt-3 border-t border-line pt-3">
      <p class="text-[10px] font-bold uppercase tracking-wide text-muted-foreground">${translate("How it works")}</p>
      <ul class="mt-2 space-y-1.5">
        ${(entry.how || []).map((item) => `
          <li class="flex gap-2 text-sm text-muted-foreground">
            <span class="mt-[7px] size-1 shrink-0 rounded-full bg-muted-foreground"></span>
            <span>${translate(item.en)}</span>
          </li>`).join("")}
      </ul>
    </div>

    <div class="mt-3 border-t border-line pt-3">
      <p class="text-[10px] font-bold uppercase tracking-wide text-muted-foreground">${translate("Related")}</p>
      <div class="mt-2 flex flex-col gap-0.5">
        ${(entry.links || []).map((link) => `
          <a href="${link.path(currentCompany()?.id)}"
            class="flex items-center gap-2 rounded-lg px-2 py-1.5 text-sm text-foreground hover:bg-muted transition-colors cursor-pointer">
            <span class="material-symbols-outlined text-[18px]! text-muted-foreground">${escapeHtml(link.icon)}</span>
            <span class="flex-1">${translate(link.label.en)}</span>
            <span class="material-symbols-outlined text-[16px]! text-muted-foreground">arrow_forward</span>
          </a>`).join("")}
      </div>
    </div>
  </div>`

/**
 * Renders the page-help trigger and its panel for a registry key.
 * Returns an empty string (and warns) when the key has no entry, so a typo
 * never breaks the page.
 * @param {string} key - Key in PAGE_HELP, e.g. "company_tickets".
 * @returns {string} Trigger + <template> markup.
 */
export const pageHelp = (key) => {
  const entry = PAGE_HELP[key]

  if (!entry) {
    console.warn(`[pageHelp] no help entry for "${key}"`)
    return ""
  }

  if (!registeredKeys.has(key)) {
    registerDictionary(buildPageHelpDictionary(entry))
    registeredKeys.add(key)
  }

  return `
    <span class="inline-flex" ${popover({
      position: "bottom",
      offset: 8,
      classes: "bg-card border border-line shadow-xl overflow-hidden"
    })}>
      <button type="button" data-popover-trigger
        aria-label="${translate("About this page")}"
        aria-haspopup="dialog"
        aria-expanded="false"
        class="inline-flex h-6 w-6 cursor-pointer items-center justify-center rounded-full text-muted-foreground hover:bg-muted hover:text-foreground transition-colors">
        <span class="material-symbols-outlined text-[18px]!">info</span>
      </button>
      <template data-popover-target="content">${panelHTML(entry)}</template>
    </span>`
}
