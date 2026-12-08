// Company Ticket visibility helpers — one source of truth for the two levels
// on the Help Center ticket (company_wide / only_me). The Rails enum owns the
// values; this file owns the labels, icons, tooltip copy, and badge markup.
import { escapeHtml, translate, tooltip } from "controllers/helpers/ui_helpers"
import { companyTime, utcTime } from "controllers/helpers/time_helpers"

const VISIBILITY_META = {
  only_me: {
    labelKey: "Only me",
    descriptionKey: "Only you, the company owner, and Skyceer Support can see this ticket.",
    badgeDescriptionKey: "Only the creator, the company owner, and Skyceer Support can see this ticket.",
    icon: "lock",
    classes: "bg-muted text-muted-foreground border border-line"
  },
  company_wide: {
    labelKey: "Everyone",
    descriptionKey: "All employees in your company can see this ticket. Skyceer Support can always see it.",
    badgeDescriptionKey: "All employees in your company can see this ticket. Skyceer Support can always see it.",
    icon: "groups",
    classes: "bg-primary/10 text-primary border border-primary/20"
  }
}

/**
 * @param {string} value
 * @returns {string}
 */
export const companyTicketVisibilityLabel = (value) => {
  const meta = VISIBILITY_META[value]
  return meta ? translate(meta.labelKey) : translate("Unknown")
}

/**
 * @param {string} value
 * @returns {string}
 */
export const companyTicketVisibilityDescription = (value) => {
  const meta = VISIBILITY_META[value]
  return meta ? translate(meta.descriptionKey) : ""
}

/**
 * @param {string} value
 * @returns {string}
 */
export const companyTicketVisibilityBadgeDescription = (value) => {
  const meta = VISIBILITY_META[value]
  return meta ? translate(meta.badgeDescriptionKey) : ""
}

/**
 * @param {string} value
 * @returns {string}
 */
export const companyTicketVisibilityBadge = (value) => {
  const meta = VISIBILITY_META[value] || VISIBILITY_META.only_me
  return `
    <span class="inline-flex items-center gap-1 px-2 py-0.5 text-xs font-medium rounded-md ${meta.classes}"
      ${tooltip(translate(meta.badgeDescriptionKey))}>
      <span class="material-symbols-outlined text-[14px]">${meta.icon}</span>
      ${translate(meta.labelKey)}
    </span>`
}

/**
 * @returns {{ value: string, label: string, description: string }[]}
 */
export const companyTicketVisibilityOptions = () => [
  {
    value: "only_me",
    label: translate("Only me"),
    description: translate("Only you, the company owner, and Skyceer Support can see this ticket.")
  },
  {
    value: "company_wide",
    label: translate("Everyone in company"),
    description: translate("All employees in your company can see this ticket.")
  }
]

// Activity log vocabulary — one source of truth for the ticket timeline on the
// Help Center page, the admin pool page, and the mobile admin app. The Rails
// CompanyTicketLog enum owns the values; this file owns the labels and icons.
const LOG_ACTION_LABELS = {
  created: "Created",
  assigned: "Assigned",
  status_changed: "Status Changed",
  commented: "Commented",
  rated: "Rated",
  visibility_changed: "Visibility Changed"
}

const LOG_ACTION_ICONS = {
  created: "add_circle",
  assigned: "person_add",
  status_changed: "swap_horiz",
  commented: "chat_bubble",
  rated: "star",
  visibility_changed: "lock"
}

const LOG_STATUS_LABELS = {
  open: "Open",
  in_progress: "In Progress",
  waiting_customer: "Waiting Customer",
  resolved: "Resolved",
  closed: "Closed",
  cancelled: "Cancelled"
}

const humanizeLogValue = (value) => String(value || "")
  .split("_")
  .filter(Boolean)
  .map((word) => word.charAt(0).toUpperCase() + word.slice(1))
  .join(" ")

/**
 * Display name of the log's actor; `System` for legacy rows without one.
 * Callers must escape the result before injecting it into HTML.
 * @param {any} log
 * @returns {string}
 */
export const companyTicketLogActorName = (log) => {
  const name = String(log?.actor_name || "").trim()
  return name || translate("System")
}

/**
 * Skyceer staff actors are polymorphic `User` rows; company actors are
 * `Employee` rows.
 * @param {any} log
 * @returns {boolean}
 */
export const companyTicketLogActorIsStaff = (log) => log?.actor_type === "User"

/**
 * @param {string} action
 * @returns {string} material symbol name
 */
export const companyTicketLogIcon = (action) => LOG_ACTION_ICONS[action] || "history"

/**
 * Translated action label with the `(from → to)` suffix when the log carries a
 * transition. Visibility transitions reuse the visibility labels.
 * @param {any} log
 * @returns {string}
 */
export const companyTicketLogActionLabel = (log) => {
  const action = translate(LOG_ACTION_LABELS[log?.action] || "Activity")
  if (!log?.from_status) return action

  const label = (value) => log.action === "visibility_changed"
    ? companyTicketVisibilityLabel(value)
    : translate(LOG_STATUS_LABELS[value] || humanizeLogValue(value))
  return `${action} (${label(log.from_status)} → ${label(log.to_status)})`
}

/**
 * Collapsed activity timeline shared by the Help Center ticket and the admin
 * pool ticket. The FAQ/permissions `<details class="group">` pattern is reused
 * so the chevron rotates without JS.
 * @param {{
 *   logs?: any[],
 *   open?: boolean,
 *   toggleAction?: string,
 *   time?: "company" | "utc",
 *   title?: string
 * }} options
 * @returns {string}
 */
export const companyTicketActivityHTML = ({
  logs = [],
  open = false,
  toggleAction = "",
  time = "company",
  title = translate("Activity")
} = {}) => {
  const formatTime = time === "utc" ? utcTime : companyTime
  const latest = logs[logs.length - 1]
  const entries = logs.map((log) => {
    const staffBadge = companyTicketLogActorIsStaff(log)
      ? `<span class="inline-flex items-center px-2 py-0.5 text-xs font-medium rounded-md bg-primary/10 text-primary">${translate("Skyceer Support")}</span>`
      : ""
    return `
      <div class="flex items-start gap-2 py-2 border-b border-line last:border-0">
        <span class="material-symbols-outlined text-[16px]! text-muted-foreground">${companyTicketLogIcon(log.action)}</span>
        <div class="min-w-0 flex-1">
          <p class="text-xs text-muted-foreground">
            <span class="font-semibold text-foreground">${escapeHtml(companyTicketLogActorName(log))}</span>
            ${staffBadge}
            <span class="ml-1">${companyTicketLogActionLabel(log)}</span>
          </p>
          ${log.note ? `<p class="mt-0.5 truncate text-xs text-muted-foreground">${escapeHtml(log.note)}</p>` : ""}
        </div>
        <span class="shrink-0 text-xs text-muted-foreground">${log.created_at ? formatTime(log.created_at) : ""}</span>
      </div>`
  }).join("")

  return `
    <details data-ticket-activity class="group mt-6 pt-6 border-t border-line" ${open ? "open" : ""} ${toggleAction ? `data-action="${toggleAction}"` : ""}>
      <summary class="flex cursor-pointer list-none items-center gap-2 text-sm font-bold text-muted-foreground uppercase [&::-webkit-details-marker]:hidden">
        <span class="material-symbols-outlined text-[18px]! transition-transform group-open:rotate-90">chevron_right</span>
        ${title}${logs.length ? ` (${logs.length})` : ""}
        <span class="ml-auto text-xs font-medium normal-case">${latest?.created_at ? `${translate("Last update")} ${formatTime(latest.created_at)}` : ""}</span>
      </summary>
      <div class="mt-2">
        ${entries || `<p class="text-sm text-muted-foreground">${translate("No activity yet")}</p>`}
      </div>
    </details>`
}
