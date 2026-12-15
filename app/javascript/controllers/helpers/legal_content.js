// Legal page shell (Privacy Policy + Terms of Service).
// The copy itself lives in config/legal/{en,vi}/{privacy,terms}.md and is
// served by LegalController JSON (Legal::ContentService) — this module only
// lays out the page chrome around the rendered Markdown body (styled by the
// .legal-doc rules in app/assets/tailwind/application.css). The version in
// `doc.version` comes from the Ruby constants (the consent source); a guard
// spec keeps every Markdown front-matter version in sync with them.

const pageShellHTML = (innerHTML) => `
  <div class="min-h-screen bg-background">
    <div class="mx-auto w-full max-w-3xl px-4 py-10 md:py-14">
      <a class="mb-6 flex items-center gap-2 cursor-pointer" href="/">
        <img alt="${SYSTEM_NAME} Logo" class="h-8 w-auto object-contain" src="/icon.svg">
        <span class="text-lg font-bold tracking-tight text-foreground">${SYSTEM_NAME}</span>
      </a>
      <div class="rounded-xl border border-line bg-card p-6 shadow-sm md:p-10">
        ${innerHTML}
      </div>
      <p class="mt-6 text-center text-sm text-muted-foreground">© ${new Date().getFullYear()} ${SYSTEM_NAME} Technologies Inc.</p>
    </div>
  </div>
`

// Shared Shell-First renderer for /privacy and /terms.
// `bodyHtml` is sanitized Markdown HTML (see helpers/markdown_helpers);
// title/updatedLine/otherTitle must already be escaped by the caller.
export const legalPageHTML = ({ title, updatedLine, bodyHtml, otherTitle, otherHref, signInLabel }) =>
  pageShellHTML(`
        <h1 class="text-2xl font-bold text-foreground md:text-3xl">${title}</h1>
        <p class="mt-2 text-sm text-muted-foreground">${updatedLine}</p>
        <div class="legal-doc">${bodyHtml}</div>
        <div class="mt-10 flex flex-wrap gap-4 border-t border-line pt-6">
          <a class="text-sm font-medium text-primary hover:underline cursor-pointer" href="${otherHref}">${otherTitle}</a>
          <a class="text-sm font-medium text-primary hover:underline cursor-pointer" href="/sign_in">${signInLabel}</a>
        </div>
  `)

// Loading / error placeholder while the Markdown document loads.
export const legalStatusHTML = (message) =>
  pageShellHTML(`
        <p class="text-sm text-muted-foreground">${message}</p>
  `)
