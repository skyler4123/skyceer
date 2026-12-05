// Labels shared by the mobile staff workspace pages. Copy always resolves
// through translate(); the maps here only decide which key is used.
// Depends on: controllers/helpers/ui_helpers.js (translate)
// Docs: docs/MOBILE.md, docs/LANGUAGE.md
import { translate } from "controllers/helpers/ui_helpers"

const ADMIN_ROLE_LABELS = {
  super_admin: "Super admin",
  admin: "Administrator"
}

const TICKET_CATEGORY_LABELS = {
  billing: "Billing",
  technical: "Technical",
  account: "Account",
  feature_request: "Feature request",
  other: "Other"
}

/**
 * Staff role label ("Super admin" / "Administrator").
 * @param {string} role
 * @returns {string}
 */
export const mobileAdminRoleLabel = (role) => translate(ADMIN_ROLE_LABELS[role] || "Administrator")

/**
 * Ticket category label ("Feature request", "Billing", …).
 * @param {string} category
 * @returns {string}
 */
export const mobileAdminTicketCategoryLabel = (category) =>
  translate(TICKET_CATEGORY_LABELS[category] || "Other")

const STATUS_LABELS = {
  open: "Open",
  in_progress: "In progress",
  waiting_customer: "Waiting customer",
  resolved: "Resolved",
  closed: "Closed",
  cancelled: "Cancelled"
}

const STATUS_CLASSES = {
  open: "border-warning/20 bg-warning/10 text-warning",
  in_progress: "border-info/20 bg-info/10 text-info",
  waiting_customer: "border-line bg-muted text-muted-foreground",
  resolved: "border-success/20 bg-success/10 text-success",
  closed: "border-line bg-muted text-muted-foreground",
  cancelled: "border-danger/20 bg-danger/10 text-danger"
}

/**
 * Ticket status pill with a translated label (web statusBadge stays as-is so
 * stock labels such as "Low" are not reused for priorities).
 * @param {string} status
 * @returns {string}
 */
export const mobileAdminStatusBadge = (status) => {
  if (!status) return ""

  const key = String(status)
  const label = translate(STATUS_LABELS[key] || key.replace(/_/g, " "))
  const classes = STATUS_CLASSES[key] || "border-line bg-muted text-muted-foreground"

  return `
    <span class="inline-flex items-center rounded-full border px-2.5 py-0.5 text-xs font-medium ${classes}">
      ${label}
    </span>
  `
}

const PRIORITY_LABELS = {
  low: "Low priority",
  medium: "Medium priority",
  high: "High priority",
  urgent: "Urgent"
}

const PRIORITY_CLASSES = {
  low: "border-line bg-muted text-muted-foreground",
  medium: "border-info/20 bg-info/10 text-info",
  high: "border-warning/20 bg-warning/10 text-warning",
  urgent: "border-danger/20 bg-danger/10 text-danger"
}

/**
 * Priority pill with a translated label.
 * @param {string} priority
 * @returns {string}
 */
export const mobileAdminPriorityBadge = (priority) => {
  if (!priority) return ""

  const key = String(priority)
  const label = translate(PRIORITY_LABELS[key] || key)
  const classes = PRIORITY_CLASSES[key] || "border-line bg-muted text-muted-foreground"

  return `
    <span class="inline-flex items-center rounded-full border px-2.5 py-0.5 text-xs font-medium ${classes}">
      ${label}
    </span>
  `
}
