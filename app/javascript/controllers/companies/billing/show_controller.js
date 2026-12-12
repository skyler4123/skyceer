// Companies_Billing_ShowController — System → Billing (wallet + order history).
// Depends on BE: Companies::BillingController#show (wallet/orders JSON) and
//   #cancel_auto_renewal (PATCH, owner-only: turns off the active plan's
//   auto_renew; the current plan and its credits are untouched).
import Companies_LayoutController from "controllers/companies/layout_controller"

export default class Companies_Billing_ShowController extends Companies_LayoutController {
  /** @type {object | null} */ wallet = null
  /** @type {Array} */ orders = []

  async connect() {
    super.connect()

    poll(() => {
      if (currentCompany()) {
        this.loadData()
        return true
      }
      return false
    })
  }

  async loadData() {
    try {
      const response = await fetchJson(`${Helpers.company_billing_path(currentCompany().id)}.json`)
      this.wallet = response.wallet
      this.orders = response.orders || []
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || translate("Failed to load billing data") })
    }

    poll(() => {
      if (this.hasContentTarget) {
        this.renderContent()
        return true
      }
      return false
    })
  }

  async cancelAutoRenewal(event) {
    if (event) event.preventDefault()

    try {
      const response = await fetchJson(Helpers.company_billing_cancel_auto_renewal_path(currentCompany().id), { method: "PATCH" })
      toast({ type: "success", message: response.message || "" })
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || translate("Failed to cancel auto-renewal") })
    }

    await this.loadData()
  }

  formatCents(cents) {
    const currency = this.wallet?.currency || "usd"
    if (currency === "vnd") {
      return `${Number(cents || 0).toLocaleString("vi-VN")}₫`
    }
    const dollars = Number(cents || 0) / 100
    return `$${dollars.toLocaleString("en-US", { minimumFractionDigits: 2 })}`
  }

  formatCredits(value) {
    return Number(value || 0).toLocaleString("en-US")
  }

  shortId(id) {
    return (id || "").toString().slice(0, 8)
  }

  contentHTML() {
    const wallet = this.wallet || {}
    const planBalance = Number(wallet.subscription_credit_balance || 0)
    const hasPlan = planBalance > 0 || Boolean(wallet.subscription_expires_at)
    const totalBalance = Number(wallet.main_credit_balance || 0) +
      Number(wallet.promo_credit_balance || 0) +
      planBalance
    const planExpiry = wallet.subscription_expires_at
      ? Helpers.companyTime(wallet.subscription_expires_at, Helpers.DATE_FORMAT)
      : null

    const rows = this.orders.length > 0
      ? this.orders.map(o => {
          const invoice = o.invoice
          const transactions = invoice?.transactions || []
          return `
            <tr class="border-b border-line">
              <td class="py-4 px-4 text-sm">
                <p class="font-mono text-xs text-muted-foreground">${this.shortId(o.id)}</p>
                <p class="text-xs text-muted-foreground">${o.created_at ? Helpers.companyTime(o.created_at, Helpers.DATE_FORMAT) : "—"}</p>
                ${o.subscription?.status === "scheduled"
                  ? `<p class="text-[10px] text-muted-foreground">${translate("Starts")} ${Helpers.companyTime(o.subscription.starts_at, Helpers.DATE_FORMAT)}</p>`
                  : ""}
              </td>
              <td class="py-4 px-4 text-sm">
                <span class="text-xs font-semibold text-foreground">${o.kind === "subscription" ? translate("Plan") : translate("Top-up")}</span>
              </td>
              <td class="py-4 px-4 text-sm font-semibold text-foreground">${this.formatCents(o.money_amount_cents)}</td>
              <td class="py-4 px-4 text-sm font-mono text-success ">${this.formatCredits(o.credit_amount)}</td>
              <td class="py-4 px-4 text-sm">
                ${invoice
                  ? `<p class="font-mono text-xs text-muted-foreground">${invoice.invoice_number}</p>${Helpers.statusBadge(invoice.payment_status)}`
                  : `<span class="text-xs text-muted-foreground">${translate("No invoice")}</span>`}
              </td>
              <td class="py-4 px-4 text-sm">
                ${transactions.length > 0
                  ? transactions.map(t => `
                      <div class="flex items-center gap-2 py-0.5">
                        <span class="text-xs text-muted-foreground">${t.company_payment_method || "—"}</span>
                        ${Helpers.statusBadge(t.status)}
                        <span class="font-mono text-[10px] text-muted-foreground truncate max-w-[120px]">${t.gateway_reference || ""}</span>
                      </div>
                    `).join("")
                  : `<span class="text-xs text-muted-foreground">—</span>`}
              </td>
            </tr>
          `
        }).join("")
      : `
        <tr>
          <td colspan="6" class="py-10 text-center text-sm text-muted-foreground">${translate("No orders yet")}</td>
        </tr>
      `

    return `
      <div class="p-4 md:p-6 overflow-y-auto space-y-6">
        <div class="bg-card rounded-xl border border-line p-5">
          <div class="flex items-center gap-3">
            <div class="size-10 rounded-lg bg-success/10 text-success flex items-center justify-center">
              <span class="material-symbols-outlined text-[22px]">account_balance_wallet</span>
            </div>
            <div>
              <p class="text-[10px] font-bold text-muted-foreground uppercase">${translate("Credit Balance")}</p>
              <p class="text-xl font-black text-foreground">${this.formatCredits(totalBalance)}</p>
            </div>
          </div>
          <div class="grid ${hasPlan ? "grid-cols-3" : "grid-cols-2"} gap-2 mt-3 text-center">
            ${hasPlan
              ? `<div>
                  <p class="text-xs font-bold text-foreground">${this.formatCredits(planBalance)}</p>
                  <p class="text-[10px] text-muted-foreground">${translate("Plan")}</p>
                  ${planExpiry ? `<p class="text-[10px] text-muted-foreground">${translate("Expires")} ${planExpiry}</p>` : ""}
                </div>`
              : ""}
            <div>
              <p class="text-xs font-bold text-foreground">${this.formatCredits(wallet.promo_credit_balance)}</p>
              <p class="text-[10px] text-muted-foreground">${translate("Promo")}</p>
            </div>
            <div>
              <p class="text-xs font-bold text-foreground">${this.formatCredits(wallet.main_credit_balance)}</p>
              <p class="text-[10px] text-muted-foreground">${translate("Main")}</p>
            </div>
          </div>
          ${hasPlan
            ? `<p class="text-[10px] text-muted-foreground mt-3">${translate("Plan credits are used first and expire when the plan term ends. Self-serve plans are not available yet.")}</p>
               <p class="text-[10px] text-muted-foreground mt-1">${wallet.subscription_auto_renew === true ? translate("Auto-renewal: On") : translate("Auto-renewal: Off")}</p>
               ${wallet.subscription_auto_renew === true && wallet.viewer_is_company_owner === true
                 ? `<button
                      type="button"
                      data-action="click->${this.identifier}#cancelAutoRenewal"
                      class="mt-2 inline-flex items-center gap-1.5 px-3 py-1.5 bg-danger hover:bg-danger/90 text-danger-foreground rounded-lg font-medium text-xs whitespace-nowrap cursor-pointer"
                    >
                      <span class="material-symbols-outlined text-[16px]">autorenew</span>
                      ${translate("Cancel auto-renewal")}
                    </button>
                    <p class="text-[10px] text-muted-foreground mt-2">${translate("Turning this off stops the next term's credit grant. Your current plan credits stay usable until the plan ends, then unused credits expire. Pay-as-you-go top-ups still work any time.")}</p>`
                 : ""}`
            : ""}
        </div>

        <div class="bg-card rounded-xl border border-line overflow-hidden">
          <div class="px-4 py-3 border-b border-line">
            <h3 class="text-sm font-bold text-foreground">${translate("Order History")}</h3>
          </div>
          <div class="overflow-x-auto">
            <table class="w-full text-left">
              <thead>
                <tr class="text-[10px] font-bold text-muted-foreground uppercase border-b border-line">
                  <th class="py-3 px-4">${translate("Order")}</th>
                  <th class="py-3 px-4">${translate("Type")}</th>
                  <th class="py-3 px-4">${translate("Amount")}</th>
                  <th class="py-3 px-4">${translate("Credits")}</th>
                  <th class="py-3 px-4">${translate("Invoice")}</th>
                  <th class="py-3 px-4">${translate("Transactions")}</th>
                </tr>
              </thead>
              <tbody>${rows}</tbody>
            </table>
          </div>
        </div>
      </div>
    `
  }
}
