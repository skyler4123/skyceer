import { Controller } from "@hotwired/stimulus"
import { escapeHtml, translate, toast, form } from "controllers/helpers/ui_helpers"
import { utcTime } from "controllers/helpers/time_helpers"
import {
  mobileMain,
  mobileHeader,
  mobileHumanize,
  renderMobileError
} from "controllers/helpers/mobile_helpers"
import {
  mobileAdminPriorityBadge,
  mobileAdminStatusBadge,
  mobileAdminTicketCategoryLabel
} from "controllers/helpers/mobile_admin_helpers"
import { ticketAttachmentError } from "controllers/helpers/ticket_helpers"
import {
  companyTicketLogActorName,
  companyTicketLogActorIsStaff
} from "controllers/helpers/company_ticket_helpers"

// Staff ticket detail — replies, pick up/resolve/close/reopen, attachments and
// live comment/status updates through the ticket's company channel.
// Depends on BE: Mobile::Admin::TicketsController#show +
//                Admin::CompanyTicketsController#show|assign|resolve|close|reopen|comment
// Endpoints: GET /mobile/admin/tickets/:id (shell),
//            GET /admin/company_tickets/:id.json,
//            POST /admin/company_tickets/:id/assign|resolve|close|reopen|comment
// Docs: docs/MOBILE.md §4, §8
export default class Mobile_Admin_Tickets_ShowController extends Controller {
  /** @type {any|null} */
  ticket = null

  /** @type {boolean} */
  subscribed = false

  /** @type {Array<{unsubscribe: Function}>} */
  unsubscribers = []

  async connect() {
    await this.refresh()
  }

  disconnect() {
    this.unsubscribers.forEach((handle) => handle?.unsubscribe?.())
    this.unsubscribers = []
    this.subscribed = false
  }

  async refresh() {
    try {
      const response = await fetchJson(this.element.dataset.jsonUrl)
      this.ticket = response.company_ticket
      this.render()
      this.subscribe()
    } catch (error) {
      renderMobileError(this.element, error, () => this.refresh())
    }
  }

  /**
   * Subscribe to the ticket's company channel once. The token minted in the
   * layout includes this channel (StaffWebsocketConcern); the event envelope
   * carries only the ticket id, so every event refetches the detail.
   */
  subscribe() {
    if (this.subscribed || !this.ticket?.company?.id || !window.WEBSOCKET) return

    const channel = WEBSOCKET.channelName("company", this.ticket.company.id)
    if (!channel) return

    this.subscribed = true
    this.unsubscribers = [
      WEBSOCKET.subscribe(channel, "company_ticket_commented", (data) => this.handleSocket(data)),
      WEBSOCKET.subscribe(channel, "company_ticket_status_changed", (data) => this.handleSocket(data))
    ].filter(Boolean)
  }

  handleSocket(data) {
    if (!this.ticket || data?.id !== this.ticket.id) return

    this.refresh()
  }

  render({ preserveDraft = true } = {}) {
    // Socket refreshes and the Refresh button replace the page content; keep a
    // reply the staff member is still typing instead of discarding it. A
    // successful post clears the box instead of restoring the sent text.
    const draft = preserveDraft
      ? this.element.querySelector("#ticket-reply")?.value || ""
      : ""
    const activityOpen = !!this.element.querySelector("[data-ticket-activity][open]")

    this.element.innerHTML = this.contentHTML()

    if (activityOpen) {
      this.element.querySelector("[data-ticket-activity]")?.setAttribute("open", "")
    }

    if (!draft) return
    const textarea = this.element.querySelector("#ticket-reply")
    if (textarea) textarea.value = draft
  }

  contentHTML() {
    const ticket = this.ticket
    if (!ticket) return ""

    return `
      ${mobileHeader({ title: "Ticket", backPath: Helpers.mobile_admin_tickets_path() })}
      ${mobileMain(`
        <div class="flex flex-col gap-4">
          <section class="rounded-xl border border-line bg-card p-4 shadow-sm">
            <div class="flex flex-wrap items-center gap-1.5">
              ${mobileAdminPriorityBadge(ticket.priority)}
              ${mobileAdminStatusBadge(ticket.status)}
              <span class="rounded-md bg-muted/60 px-2 py-0.5 text-[11px] font-medium text-muted-foreground">
                ${escapeHtml(mobileAdminTicketCategoryLabel(ticket.ticket_category))}
              </span>
            </div>
            <h2 class="mt-2 text-lg font-bold leading-tight text-foreground">${escapeHtml(ticket.name)}</h2>
            <p class="mt-1 text-xs text-muted-foreground">${escapeHtml(ticket.company?.name || translate("Unknown company"))}</p>
            ${ticket.description ? `<p class="mt-3 whitespace-pre-line text-sm text-foreground">${escapeHtml(ticket.description)}</p>` : ""}
            ${this.attachmentsHTML(ticket.attachments)}
          </section>

          ${this.metaHTML(ticket)}

          ${this.actionsHTML(ticket)}

          ${this.activityHTML(ticket.logs)}

          <section class="rounded-xl border border-line bg-card p-4 shadow-sm">
            <h3 class="text-sm font-bold uppercase text-muted-foreground">${translate("Comments")}</h3>
            <div class="mt-2 flex flex-col">
              ${(ticket.comments || []).length
                ? ticket.comments.map((comment) => this.commentHTML(comment)).join("")
                : `<p class="py-3 text-sm text-muted-foreground">${translate("No comments yet")}</p>`}
            </div>
          </section>

          ${this.replyFormHTML(ticket)}

          <button type="button" data-action="click->${this.identifier}#refresh"
            class="flex h-11 w-full cursor-pointer items-center justify-center gap-2 rounded-lg bg-card text-sm font-semibold text-foreground shadow-sm ring-1 ring-line transition-colors hover:bg-background">
            <span class="material-symbols-outlined text-lg">refresh</span>
            ${translate("Refresh")}
          </button>
        </div>
      `)}
    `
  }

  metaHTML(ticket) {
    return `
      <section class="grid grid-cols-2 gap-2 rounded-xl border border-line bg-card p-4 shadow-sm">
        ${this.metaRowHTML("Requester", ticket.employee?.name)}
        ${this.metaRowHTML("Assignee", ticket.assigned_user?.name || ticket.assigned_user?.email)}
        ${this.metaRowHTML("First response", ticket.first_responded_at ? utcTime(ticket.first_responded_at) : null)}
        ${this.metaRowHTML("Rating", ticket.rate ? `${ticket.rate} / 5` : null)}
      </section>
    `
  }

  metaRowHTML(label, value) {
    return `
      <div class="rounded-lg border border-line bg-background p-2.5">
        <p class="text-xs text-muted-foreground">${translate(label)}</p>
        <p class="mt-0.5 truncate text-sm font-medium text-foreground">${escapeHtml(value || "—")}</p>
      </div>
    `
  }

  actionsHTML(ticket) {
    const button = (action, label, primary = false) => `
      <button type="button" data-action="click->${this.identifier}#${action}"
        class="cursor-pointer rounded-lg px-4 py-2 text-sm font-medium transition-colors ${primary
          ? "bg-primary text-primary-foreground hover:bg-primary/90"
          : "text-muted-foreground hover:bg-muted"}">
        ${translate(label)}
      </button>`

    let buttons = ""
    if (!ticket.assigned_user) {
      buttons = button("pickUp", "Pick Up", true)
    } else if (ticket.status === "resolved") {
      buttons = button("close", "Close", true) + button("reopen", "Reopen")
    } else if (ticket.status === "closed" || ticket.status === "cancelled") {
      buttons = button("reopen", "Reopen")
    } else {
      buttons = button("resolve", "Resolve", true)
    }

    return `<div class="flex flex-wrap gap-2">${buttons}</div>`
  }

  activityHTML(logs) {
    if (!logs?.length) return ""

    return `
      <details data-ticket-activity class="rounded-xl border border-line bg-card p-4 shadow-sm">
        <summary class="cursor-pointer text-sm font-bold uppercase text-muted-foreground">${translate("Activity")}</summary>
        <div class="mt-2 flex flex-col gap-1.5">
          ${logs.map((log) => `
            <div class="flex flex-wrap items-center gap-2 text-xs text-muted-foreground">
              <span class="material-symbols-outlined text-base">history</span>
              <span class="font-semibold text-foreground">${escapeHtml(companyTicketLogActorName(log))}</span>
              ${companyTicketLogActorIsStaff(log)
                ? `<span class="rounded-md bg-primary/10 px-2 py-0.5 text-[11px] font-medium text-primary">${translate("Skyceer Support")}</span>`
                : ""}
              <span>${escapeHtml(translate(mobileHumanize(log.action)))}${log.from_status
                ? ` (${escapeHtml(translate(mobileHumanize(log.from_status)))} → ${escapeHtml(translate(mobileHumanize(log.to_status)))})`
                : ""}</span>
              <span class="ml-auto shrink-0">${log.created_at ? utcTime(log.created_at) : ""}</span>
            </div>
          `).join("")}
        </div>
      </details>
    `
  }

  commentHTML(comment) {
    return `
      <div class="flex flex-col gap-1 border-b border-line py-3 last:border-0">
        <div class="flex flex-wrap items-center gap-2">
          <span class="text-sm font-bold text-foreground">${escapeHtml(comment.author_name || "—")}</span>
          ${comment.author_type === "User"
            ? `<span class="inline-flex items-center rounded-md bg-primary/10 px-2 py-0.5 text-[11px] font-medium text-primary">${translate("Skyceer Support")}</span>`
            : ""}
          <span class="text-xs text-muted-foreground">${comment.created_at ? utcTime(comment.created_at) : ""}</span>
        </div>
        <p class="whitespace-pre-line text-sm text-foreground">${escapeHtml(comment.message)}</p>
        ${this.attachmentsHTML(comment.attachments)}
      </div>
    `
  }

  attachmentsHTML(attachments) {
    if (!attachments?.length) return ""

    return `
      <div class="mt-2 flex flex-wrap gap-2">
        ${attachments.map((attachment) => attachment.image
          ? `<a href="${escapeHtml(attachment.url)}" target="_blank" rel="noopener" class="block shrink-0 cursor-pointer">
              <img src="${escapeHtml(attachment.url)}" alt="${escapeHtml(attachment.filename)}"
                class="h-20 w-20 rounded-lg border border-line object-cover" />
            </a>`
          : `<a href="${escapeHtml(attachment.url)}" target="_blank" rel="noopener"
              class="flex shrink-0 cursor-pointer items-center gap-2 rounded-lg border border-line px-3 py-2 text-sm text-muted-foreground hover:bg-muted">
              <span class="material-symbols-outlined text-xl">description</span>
              <span class="max-w-[160px] truncate">${escapeHtml(attachment.filename)}</span>
            </a>`).join("")}
      </div>
    `
  }

  replyFormHTML(ticket) {
    return form({
      action: Helpers.comment_admin_company_ticket_path(ticket.id),
      method: "POST",
      attributes: `data-action="submit->${this.identifier}#handleReply" class="flex flex-col gap-2 rounded-xl border border-line bg-card p-4 shadow-sm"`,
      html: `
        <label for="ticket-reply" class="text-sm font-bold text-foreground">${translate("Reply as Skyceer support")}</label>
        <textarea id="ticket-reply" name="company_ticket_comment[message]" rows="3" required
          placeholder="${translate("Reply as Skyceer support")}"
          class="w-full rounded-lg border border-line bg-background px-3 py-2 text-sm text-foreground outline-none transition-colors placeholder:text-muted-foreground focus:border-primary/40"></textarea>
        <div class="flex flex-col gap-1">
          <input type="file" name="company_ticket_comment[file_attachments][]"
            accept="image/png,image/jpeg,.xls,.xlsx"
            class="cursor-pointer text-sm text-muted-foreground" />
          <span class="text-xs text-muted-foreground">${translate("1 image (PNG/JPEG, up to 2MB) or 1 Excel file (up to 1MB)")}</span>
        </div>
        <button type="submit"
          class="mt-1 flex h-11 cursor-pointer items-center justify-center rounded-lg bg-primary px-4 text-sm font-semibold text-primary-foreground transition-colors hover:bg-primary/90">
          ${translate("Post Reply")}
        </button>
      `
    })
  }

  async runMemberAction(event, pathFn, successMessage) {
    event.preventDefault()
    try {
      await fetchJson(pathFn(this.ticket.id), { method: "POST" })
      await this.refresh()
      toast({ type: "success", message: successMessage })
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || translate("Action failed") })
    }
  }

  pickUp(event) {
    return this.runMemberAction(event, Helpers.assign_admin_company_ticket_path, translate("Ticket assigned to you"))
  }

  resolve(event) {
    return this.runMemberAction(event, Helpers.resolve_admin_company_ticket_path, translate("Ticket resolved"))
  }

  close(event) {
    return this.runMemberAction(event, Helpers.close_admin_company_ticket_path, translate("Ticket closed"))
  }

  reopen(event) {
    return this.runMemberAction(event, Helpers.reopen_admin_company_ticket_path, translate("Ticket reopened"))
  }

  async handleReply(event) {
    event.preventDefault()
    const formEl = event.target
    const picked = formEl.querySelector('input[type="file"]')?.files?.[0]
    const attachmentError = ticketAttachmentError(picked)
    if (attachmentError) {
      toast({ type: "error", message: attachmentError })
      return
    }

    try {
      const response = await fetchJson(Helpers.comment_admin_company_ticket_path(this.ticket.id), {
        method: "POST",
        body: new FormData(formEl)
      })
      if (response.company_ticket_comment) this.appendComment(response.company_ticket_comment)
      formEl.reset()
      toast({ type: "success", message: translate("Comment posted") })
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || translate("Failed to post comment") })
    }
  }

  appendComment(comment) {
    if (!this.ticket) return

    const comments = this.ticket.comments || []
    if (comments.some((existing) => existing.id === comment.id)) return

    this.ticket.comments = [ ...comments, comment ]
      .sort((a, b) => new Date(a.created_at) - new Date(b.created_at))
    this.render({ preserveDraft: false })
  }
}
