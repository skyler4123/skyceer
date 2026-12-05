// Labels shared by the mobile staff workspace pages. Copy always resolves
// through translate(); the maps here only decide which key is used.
// Depends on: controllers/helpers/ui_helpers.js (translate)
// Docs: docs/MOBILE.md, docs/LANGUAGE.md
import { translate } from "controllers/helpers/ui_helpers"

const ADMIN_ROLE_LABELS = {
  super_admin: "Super admin",
  admin: "Administrator"
}

/**
 * Staff role label ("Super admin" / "Administrator").
 * @param {string} role
 * @returns {string}
 */
export const mobileAdminRoleLabel = (role) => translate(ADMIN_ROLE_LABELS[role] || "Administrator")
