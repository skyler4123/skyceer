// Shared language preference store. The `language_code` cookie is the single
// source of truth for both the server (I18n.locale) and the client
// (translate()), so a language switch applies to the flash and the page at the
// same time. localStorage is kept as a fallback for preferences saved before
// the cookie existed; syncLanguageCode() copies them into the cookie once.
//
// Docs: docs/LANGUAGE.md §2.1
export const LANGUAGE_COOKIE = "language_code"
export const LANGUAGE_STORAGE_KEY = "languageCode"
// Canonical language order, mirroring PUBLISHED_LOCALES on the server:
// Vietnamese is intentionally last (added after es/fr/id) — do not move it
// back to second. The order doubles as the language-switcher order.
export const LANGUAGE_CODES = ["en", "es", "fr", "id", "vi"]

const normalizeLanguageCode = (code) => {
  const value = String(code || "").toLowerCase()
  return LANGUAGE_CODES.includes(value) ? value : LANGUAGE_CODES[0]
}

const readCookie = (name) => {
  const row = document.cookie
    .split(";")
    .map((entry) => entry.trim())
    .find((entry) => entry.startsWith(`${name}=`))
  if (!row) return null

  return decodeURIComponent(row.slice(name.length + 1))
}

const writeCookie = (code) => {
  document.cookie = `${LANGUAGE_COOKIE}=${encodeURIComponent(code)}; path=/; max-age=31536000; SameSite=Lax`
}

const readStorage = () => {
  try {
    return localStorage.getItem(LANGUAGE_STORAGE_KEY)
  } catch (_) {
    return null
  }
}

/**
 * The active language code. The cookie wins because the server reads the same
 * cookie; localStorage only supplies a pre-cookie preference.
 * @returns {string} `en` (default), `es`, `fr`, `id`, or `vi` (last).
 */
export const currentLanguageCode = () => {
  return normalizeLanguageCode(readCookie(LANGUAGE_COOKIE) || readStorage() || "en")
}

/**
 * Persists an explicit language choice to both stores.
 * @param {string} code
 */
export const setLanguageCode = (code) => {
  if (!code) return

  const normalized = normalizeLanguageCode(code)

  try {
    localStorage.setItem(LANGUAGE_STORAGE_KEY, normalized)
  } catch (_) {
    // Private browsing or storage disabled: the cookie still reaches the server.
  }

  writeCookie(normalized)
}

/**
 * Makes both stores agree on every page load and migrates a legacy
 * localStorage-only preference into the cookie.
 * @returns {string} the active language code.
 */
export const syncLanguageCode = () => {
  const code = currentLanguageCode()

  try {
    localStorage.setItem(LANGUAGE_STORAGE_KEY, code)
  } catch (_) {
    // See setLanguageCode.
  }

  if (readCookie(LANGUAGE_COOKIE) !== code) writeCookie(code)

  return code
}
