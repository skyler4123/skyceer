// Shared ticket attachment rule — one owner for the type/size contract that
// both the web admin detail and the mobile admin detail mirror. The server
// (CompanyTicketComment validations) stays the final authority.
// Docs: docs/MOBILE.md, docs/superpowers/plans/2026-11-26-company-ticket-visibility.md
import { translate } from "controllers/helpers/ui_helpers"

export const TICKET_IMAGE_TYPES = [ "image/png", "image/jpeg" ]
export const TICKET_FILE_TYPES = [
  "application/vnd.ms-excel",
  "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
]

/**
 * Validation message for one picked comment attachment, or null when accepted.
 * @param {File|null|undefined} file
 * @returns {string|null}
 */
export const ticketAttachmentError = (file) => {
  if (!file) return null

  const isImage = TICKET_IMAGE_TYPES.includes(file.type)
  if (!isImage && !TICKET_FILE_TYPES.includes(file.type)) {
    return translate("Only PNG/JPEG images or Excel files are allowed")
  }

  const maxSize = isImage ? 2 * 1024 * 1024 : 1 * 1024 * 1024
  if (file.size > maxSize) {
    return translate("File is too big (images up to 2MB, Excel up to 1MB)")
  }

  return null
}
