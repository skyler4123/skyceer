# Language/Translate System

## 1. Overview

The app has **two localization layers plus a shared language cookie**:

1. **Public homepage (SEO): server-side Rails `I18n`.** The URL is the source
   of truth: `/` is English (`en`), `/es` is Spanish (`es`), `/fr` is French
   (`fr`), `/id` is Indonesian (`id`), and `/vi` is Vietnamese (`vi`, last). Every crawled
   string, meta tag, and JSON-LD value is rendered in the server response from
   `config/locales/home.en.yml` / `home.vi.yml`. Do **not** use the client-side
   `translate()` helper for homepage copy.
2. **Signed-in app UI: client-side dictionary.** `translate()` renders labels
   from `dictionary.js` using the active code from the shared cookie
   (localStorage is the legacy fallback). The homepage language switcher writes
   this preference on explicit click so the app UI follows the chosen locale,
   but it never redirects automatically.
3. **Shared language cookie (`language_code`).** The same explicit choice is
   mirrored into a cookie because it is the only store the server can read.
   `ApplicationController#switch_locale_from_cookie` sets `I18n.locale` from it
   on every request (so flashes and `<html lang>` match), and `translate()`
   reads it first (localStorage is the legacy fallback). The homepage URL stays
   authoritative for homepage content; the cookie never changes `/` vs `/vi`.

| Property | Value |
|----------|-------|
| Homepage locales | `en` at `/`, `es` at `/es`, `fr` at `/fr`, `id` at `/id`, `vi` at `/vi` (`PUBLISHED_LOCALES`, in that order — Vietnamese last) |
| Homepage translation files | `config/locales/home.en.yml`, `config/locales/home.es.yml`, `config/locales/home.fr.yml`, `config/locales/home.id.yml`, `config/locales/home.vi.yml` |
| App storage key | `languageCode` (localStorage) + `language_code` (cookie) |
| App default language | `en` (English) |
| App storage location | Cookie is canonical; localStorage is the legacy fallback/mirror |
| Homepage switcher | Real `<a>` links with `hreflang`/`lang`; no auto-redirect |

---

## 2. Architecture

### 2.1 App UI (client-side)

The app-UI translation system consists of these components:

| Component | File | Responsibility |
|-----------|------|-------------|
| **Dictionary** | `app/javascript/controllers/helpers/dictionary.js` | Stores all translation keys and localized strings |
| **Language store** | `app/javascript/controllers/helpers/language_helpers.js` | Cookie-first `currentLanguageCode()`, `setLanguageCode()`, `syncLanguageCode()` — the shared BE/FE source |
| **translate()** | `app/javascript/controllers/helpers/ui_helpers.js` | Looks up translations based on `currentLanguageCode()` |
| **LanguageController** | `app/javascript/controllers/language_controller.js` | Handles language switching via UI |

### Flow

```
User clicks language button
       ↓
LanguageController calls setLanguageCode()
       ↓
language_code cookie + localStorage.languageCode both updated
       ↓
Page reloads (hard reload); the server reads the cookie
       ↓
translate() reads currentLanguageCode() (cookie → localStorage → "en")
       ↓
Returns translated string from dictionary.js
```

### 2.2 Homepage (server-side, SEO)

The homepage never uses that client-side flow for crawled copy. `HomeController`
resolves `en` or `vi` from the URL, wraps the action in `I18n.with_locale`, and
the ERB renders `t("home.*")` from `config/locales/home.<locale>.yml`. The
language switcher is a plain anchor; `home/language_controller.js` mirrors the
click into `localStorage.languageCode` and the `language_code` cookie for the
signed-in app UI and server-rendered copy.

---

## 3. Supported Languages

| Code | Language | Homepage | App UI |
|------|----------|----------|--------|
| `en` | English | `/` | `languageCode=en` |
| `es` | Español | `/es` | `languageCode=es` |
| `fr` | Français | `/fr` | `languageCode=fr` |
| `id` | Bahasa Indonesia | `/id` | `languageCode=id` |
| `vi` | Tiếng Việt | `/vi` | `languageCode=vi` |

Vietnamese is intentionally last in every list in this document and in code:
it was added after Spanish, French, and Indonesian, so it reads as the newest
supported language. Do not move it back to second.

The homepage allowlist is `PUBLISHED_LOCALES` in
`config/initializers/constants.rb`. Only published locales get routes, switcher
links, hreflang, sitemap entries, and indexing.

The app language is also mirrored into the `language_code` cookie (one year,
path `/`). The server validates it against `PUBLISHED_LOCALES` and falls back to
`DEFAULT_LOCALE` for anything else. The homepage ignores the cookie for content
because its locale must stay URL-driven for SEO and caching.

Server-rendered app copy falls back to English when a Spanish, French, Indonesian, or Vietnamese key is missing
(`config.i18n.fallbacks = [ :en ]`) so validation messages and helpers never show
"translation missing". The homepage still must be complete:
`spec/i18n/home_locale_completeness_spec.rb` enforces `home.*` key parity, so the
fallback never hides a missing homepage key in CI.

---

## 4. Dictionary Structure

The dictionary is a JavaScript object where:
- **Keys** are the English strings (used as the master key and fallback value)
- **Values** are objects containing Spanish (`es`), French (`fr`),
  Indonesian (`id`), and Vietnamese (`vi`) translations — always in that
  order, Vietnamese last (see §3)

```javascript
// app/javascript/controllers/helpers/dictionary.js
export const dictionary = () => {
  return {
    "Dashboard": {
      es: "Panel de control",
      fr: "Tableau de bord",
      id: "Dasbor",
      vi: "Bảng điều khiển",
    },
    "New Company": {
      vi: "Công Ty Mới",
    },
    "Create Company": {
      vi: "Tạo Công Ty",
    },
    "Billing": {
      vi: "Thanh Toán",
    },
    "Cancel": {
      vi: "Hủy",
    }
  }
}
```

---

## 5. How translate() Works

```javascript
// app/javascript/controllers/helpers/ui_helpers.js
export const translate = (key) => {
  // Cookie first (the server reads the same value), then legacy localStorage.
  const lang = currentLanguageCode();

  // Return translation if found, otherwise return the key itself (fallback)
  return dictionary()[key]?.[lang] || key;
};
```

### Behavior

| Scenario | Return Value |
|----------|-----------|
| Key exists in dictionary for `es` and language is Spanish | Spanish translation |
| Key exists in dictionary for `fr` and language is French | French translation |
| Key exists in dictionary for `id` and language is Indonesian | Indonesian translation |
| Key exists in dictionary for `vi` and language is Vietnamese | Vietnamese translation |
| Key missing in dictionary or language is English | Returns the English key itself (no translation object needed) |
| `language_code` cookie and `localStorage.languageCode` disagree | The cookie wins, matching what the server used for the response |

`language_controller.js#connect` calls `syncLanguageCode()` on every page load,
so both stores settle on the same code (and a pre-cookie localStorage-only
preference is migrated into the cookie once).

---

## 6. Usage Guidelines (MANDATORY)

> **Applies to JS-rendered app UI.**
>
> **When adding any new text/string to app UI, you MUST use `translate()` first.**
>
> **If the translated word doesn't exist in dictionary.js yet, you MUST add/update it to dictionary.js.**
>
> **Homepage exception:** server-rendered marketing copy uses
> `t("home.*")` from `config/locales/home.<locale>.yml`; do not put it in
> `dictionary.js`.
>
> **Server-rendered app copy (flashes, `<html lang>`):** use `t("...")` in the
> controller/view and add the key to `config/locales/en.yml` and the matching
> locale file for each language (`es.yml`, `fr.yml`, `id.yml`, `vi.yml` — vi last). The request locale comes from the `language_code`
> cookie, so the server output matches the client dictionary.
>
> **Page-scoped editorial content exception:** long-form content that would bloat
> every page (the System FAQ's ~170 bilingual answers) lives in a page-scoped
> content module with `{ en, vi }` pairs. The page dynamically imports that module
> and calls `registerDictionary()` before rendering, so `translate()` still
> resolves every string. UI chrome (search, buttons, badges) stays in
> `dictionary.js`. See `docs/FAQ.md` §5. This exception is only for content
> corpora, not for ordinary labels or controls.
>
> **Page Help is ordinary UI copy, not a content corpus:** its English strings
> live in `app/javascript/controllers/page_help/content.js` and its Vietnamese
> lives in `dictionary.js` under `// === Page Help ===`. Do not put `{ en, vi }`
> pairs in the content file. See `docs/PAGE_HELP.md` §7.

### Pattern Examples

```javascript
// ✅ CORRECT - Using translate()
${translate("Dashboard")}
${tooltip(translate("Click to edit"))}
<p class="text-sm">${translate("Save")}</p>

// ❌ WRONG - Using raw strings directly
${"Dashboard"}
${"Click to edit"}
<p>Save</p>
```

### Workflow for New Strings

1. Use `translate("Your New String")` in your template
2. Run the app - it will display "Your New String" (fallback to key)
3. Add the translations to `dictionary.js` (canonical order: `es`, `fr`, `id`, `vi` last):
   ```javascript
   "Your New String": {
     es: "Tu nueva cadena",
     fr: "Votre nouvelle chaîne",
     id: "String baru Anda",
     vi: "Chuỗi mới của bạn",
   },
   ```

### Adding Words Without Translations (IMPORTANT)

If you need to add a word/phrase that **doesn't exist in dictionary.js yet**, follow this rule:

> **The key is the English value** (source of truth). Add an `es`, `fr`, `id`,
> and `vi` entry for every new string, in canonical order with Vietnamese last
> (see §3) — a dictionary entry that carries only `vi` is legacy shape, not the
> pattern for new strings.

**Example - Adding "System Design":**
```javascript
"System Design": {
  es: "Diseño del sistema",
  fr: "Conception du système",
  id: "Desain Sistem",
  vi: "Thiết Kế Hệ Thống",
},
```

**Example - Adding "Employee Management":**
```javascript
"Employee Management": {
  es: "Gestión de empleados",
  fr: "Gestion des employés",
  id: "Manajemen Karyawan",
  vi: "Quản Lý Nhân Viên",
},
```

This ensures the fallback works correctly: when a translation is missing, users will see the English key instead of a blank or broken display.

---

## 7. Translation Policy

supports multi-language, so every new "word" added to the UI should use `translate()`. This ensures the platform is accessible to Vietnamese-speaking users.

However, this is a practical rule, not an absolute one. Some words are globally understood and translating them can make the interface more confusing than helpful:

| Skip Translation | Reason |
|-----------------|--------|
| `username`, `password` | Universal tech terms — users expect them in English |
| `admin`, `administrator` | Role names universally recognized |
| `email`, `login`, `logout` | Standard UI vocabulary |
| Brand names, product codes | Proper nouns — no translation needed |
| Placeholder code examples | Technical examples (JSON, URLs) — translating would confuse |

**Rule of thumb**: If a word looks awkward or unrecognizable when translated, leave it in English. The `translate()` fallback guarantees English display when no translation exists, so it's always safe to start without a dictionary entry **for app UI**. This does not apply to the homepage: `home.*` must be complete for every published locale.

**Do NOT skip `translate()` for**: labels, section headings, button text, navigation items, error messages, status labels, empty-state messages, or tooltip text. These should always have an entry for every supported language in `dictionary.js` (`es`, `fr`, `id`, `vi` last).

---

## 8. How to Switch Language

### Via Code

```javascript
import { setLanguageCode } from "controllers/helpers/language_helpers"

setLanguageCode("vi")   // Writes localStorage + the language_code cookie
window.location.reload() // Required to apply
```

### From UI (Header)

The language switcher is in the desktop header (see `companies/layout_controller.js`)
and the signed-in mobile header (see `helpers/mobile_helpers.js`). Both render
the shared `languageOptionsHTML()` menu from `helpers/ui_helpers.js`. Click
triggers `data-language-code-param` → `LanguageController#changeLanguage` →
`setLanguageCode()` writes localStorage **and** the `language_code` cookie →
refreshes. A browser calls `window.location.reload()`. The Android shell calls
`SkyceerMobile.reloadTabs()` instead, because each bottom tab owns a WebView;
`MainActivity` refreshes every loaded tab's current destination so no cached tab
keeps the old language. Sign-in and the mobile operation-console top bars do not
render the switch.

---

## 9. Adding a New Language

The project currently supports English, Spanish, French, Indonesian, and Vietnamese (added last, in that order). A new locale is a
deliberate multi-layer change:

1. **Homepage (SEO):** add the locale to `PUBLISHED_LOCALES`, add
   `config/locales/home.<locale>.yml` with every `home.*` key, extend
   `OG_LOCALES` in `config/initializers/constants.rb`, add the route constraint, and update
   hreflang/sitemap/switcher tests. The homepage locale must be complete:
   `spec/i18n/home_locale_completeness_spec.rb` enforces `home.*` parity.
   Non-homepage app copy falls back to English for missing keys.
2. **App UI:** add the option to `languageOptionsHTML()` in
   `app/javascript/controllers/helpers/ui_helpers.js` (used by both the desktop
   and mobile headers) and add translations to `dictionary.js` for every key:
   ```javascript
   "Save": {
     es: "Guardar",
     fr: "Enregistrer",
     id: "Simpan",
     vi: "Lưu",
     ja: "保存",
   },
   ```
   (a newly added language goes after the current last one, `vi`)
3. **Server-rendered app copy:** add the flash/`<html lang>` keys to
   `config/locales/en.yml` and the matching locale file for each language
   (`es.yml`, `fr.yml`, `id.yml`, `vi.yml` — vi last). `ApplicationController` reads the `language_code` cookie; the server
   must not render English while the client dictionary renders the new language.

Do not mix the layers: homepage copy belongs in the Rails `home.*` files, app UI
copy belongs in `dictionary.js`, and server-only copy belongs in the general
locale files.

---

## 10. File Reference

| File | Description |
|------|-----------|
| `config/locales/home.en.yml` / `home.es.yml` / `home.fr.yml` / `home.id.yml` / `home.vi.yml` | Server-rendered homepage copy |
| `config/locales/en.yml` / `es.yml` / `fr.yml` / `id.yml` / `vi.yml` | Server-rendered app copy (flashes, `<html lang>`) |
| `app/helpers/home_helper.rb` | Homepage canonical/hreflang/OG/JSON-LD helpers |
| `app/views/home/index.html.erb` | Homepage using `home.*` Rails i18n keys |
| `app/views/home/sitemap.xml.erb` / `robots.text.erb` | Localized sitemap and robots |
| `app/javascript/controllers/home/language_controller.js` | Syncs homepage switcher → `languageCode` + cookie |
| `app/javascript/controllers/helpers/language_helpers.js` | Cookie-first language store shared by BE and FE |
| `app/javascript/controllers/helpers/dictionary.js` | App UI translation dictionary |
| `app/javascript/controllers/helpers/ui_helpers.js` | `translate()` (cookie-first), `languageOptionsHTML()` shared menu |
| `app/javascript/controllers/helpers/mobile_helpers.js` | Signed-in mobile header language switch |
| `app/javascript/controllers/language_controller.js` | App UI language switch controller; native tab refresh with browser fallback |
| `android/.../SkyceerMobileBridge.kt` | Refreshes every loaded bottom tab after a mobile language change |
| `app/javascript/application.js` | window.translate exposure |
| `app/javascript/controllers/companies/layout_controller.js` | App UI language dropdown |

---

## 11. Best Practices

1. **App UI: always use translate()** - Never hardcode display strings.
2. **Homepage: always use Rails `t("home.*")`** - It must be in the server HTML for SEO; client-side `translate()` is too late.
3. **Keep app dictionary keys in English** - The key is the English source of truth.
4. **Update translations in the same PR** - App UI in `dictionary.js`; homepage in `home.<locale>.yml`; server-only copy in `en.yml` / `es.yml` / `fr.yml` / `id.yml` / `vi.yml` (canonical order, vi last).
5. **Homepage parity is spec-enforced** - Missing `home.*` keys fail tests; do not rely on the English fallback for homepage copy. Non-homepage app copy falls back to English so validation messages never show "translation missing".
6. **Change language through `setLanguageCode()`** - It writes the cookie and localStorage together; never update one store directly, or BE and FE will disagree.

---

*End of documentation*
