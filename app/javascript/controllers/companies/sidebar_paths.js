// URL -> sidebar item/group resolver.
//
// Every sidebar item's href is also its URL-match pattern. The sidebar renderer
// uses this module to auto-open the group that owns the current page, so no
// per-link click trigger is needed (docs/SIDEBAR.md §2 and §4).
//
// Matching rules:
// - exact pathname, or a descendant path (item path + "/")
// - the longest matching item path wins
// - ties open every group that owns a winning item
// - query strings and hashes are ignored
// - external (different-origin) URLs never match
// - `exactPath: true` opts an item out of descendant matching (container URLs
//   such as /companies/:id must not match every company page)

import { SIDEBAR_ITEMS } from "controllers/companies/sidebar_items"
import { quickLinksItems } from "controllers/companies/sidebar_quick_links"

const normalizePath = (value) => {
  const path = String(value ?? "").split(/[?#]/)[0]
  if (!path || !path.startsWith("/")) return null
  return path.length > 1 ? path.replace(/\/+$/, "") : path
}

/**
 * Resolve an item's href to a normalized same-origin pathname.
 * @param {{ href?: Function, exactPath?: boolean } | null | undefined} item
 * @param {string | null | undefined} companyId
 * @returns {string | null}
 */
export const itemPath = (item, companyId) => {
  if (!item || typeof item.href !== "function" || !companyId) return null

  try {
    const url = new URL(item.href(companyId), window.location.origin)
    if (url.origin !== window.location.origin) return null
    return normalizePath(url.pathname)
  } catch {
    return null
  }
}

/**
 * Return the most specific sidebar items that own a pathname.
 * @param {string} pathname
 * @param {string | null | undefined} companyId
 * @returns {Array<object>}
 */
export const matchingItemsForPath = (pathname, companyId) => {
  const current = normalizePath(pathname)
  if (!current) return []

  const matches = [...SIDEBAR_ITEMS, ...quickLinksItems()]
    .map((item) => ({ item, path: itemPath(item, companyId) }))
    .filter(({ item, path }) => {
      if (!path) return false
      if (current === path) return true
      return item.exactPath !== true && current.startsWith(`${path}/`)
    })

  if (matches.length === 0) return []

  const longest = Math.max(...matches.map(({ path }) => path.length))
  return matches.filter(({ path }) => path.length === longest).map(({ item }) => item)
}

/**
 * Return the group keys whose items own a pathname.
 * @param {string} pathname
 * @param {string | null | undefined} companyId
 * @returns {string[]}
 */
export const groupKeysForPath = (pathname, companyId) => {
  return [...new Set(matchingItemsForPath(pathname, companyId).map(({ group }) => group))]
}
