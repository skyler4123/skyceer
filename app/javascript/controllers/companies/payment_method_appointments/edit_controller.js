import Companies_LayoutController from "controllers/companies/layout_controller"

export default class Companies_PaymentMethodAppointments_EditController extends Companies_LayoutController {
  /** @type {{id: string, lifecycle_status: string, merchant_number: string|null, merchant_name: string|null, merchant_id: string|null, payment_method: {name: string, code: string, payment_mode: string, business_type: string}} | null} */
  appointment = null

  async connect() {
    super.connect()

    const pathParts = window.location.pathname.split("/")
    const companyId = pathParts[2]
    const appointmentId = pathParts[4]

    try {
      const response = await fetchJson(`${Helpers.edit_company_payment_method_appointment_path(companyId, appointmentId)}.json`)
      this.appointment = response.payment_method_appointment
    } catch (error) {
      toast({ type: "error", message: "Failed to load payment method" })
    }

    poll(() => {
      if (this.hasContentTarget) {
        this.renderContent()
        return true
      }
      return false
    })
  }

  modeGuide(paymentMode) {
    const guides = {
      cash: {
        icon: "payments",
        what: "The customer pays in physical cash at checkout.",
        how: "At POS, the cashier enters the amount received and the system calculates the change due.",
        doHere: "Nothing to fill in — there is no bank account or gateway to configure. Just set Enabled or Disabled and save."
      },
      external_qr: {
        icon: "qr_code_scanner",
        what: "The customer pays by scanning your store's own printed QR code with their banking app, outside Skyceer.",
        how: "At POS, the customer scans the QR code printed in the store. The cashier completes the sale only after confirming the payment arrived — for example, the bank speaker announcement.",
        doHere: "Nothing to fill in — your printed QR code lives outside Skyceer, so there are no banking details to enter here. Enable the method and save; each branch can then switch it on."
      },
      qr: {
        icon: "qr_code_2",
        what: "Skyceer shows a QR code for the payment amount at checkout.",
        how: "At POS, the customer scans the QR code shown on screen with their banking app to pay.",
        doHere: "Enter your bank account number, account holder name, and merchant or terminal ID. These details are embedded in the QR code so payments land in this account."
      },
      redirect: {
        icon: "open_in_new",
        what: "The customer is sent to the payment provider's hosted payment page to finish paying.",
        how: "The customer completes the payment on the provider's page instead of paying inside Skyceer.",
        doHere: "Enter your bank account number, account holder name, and merchant or terminal ID so the provider can route payments to you."
      }
    }

    return guides[paymentMode] || {
      icon: "payments",
      what: "This is one of the ways your company can take payment at checkout.",
      how: "Customers use this method at POS or checkout once it is enabled.",
      doHere: "Fill in any settings shown below, set Enabled or Disabled, and save."
    }
  }

  contentHTML() {
    const a = this.appointment
    if (!a) return '<div class="p-8 text-center text-muted-foreground">Payment method not found.</div>'

    const pm = a.payment_method
    const guide = this.modeGuide(pm.payment_mode)
    const companyId = window.location.pathname.split("/")[2]

      const showBanking = pm.payment_mode !== 'cash' && pm.payment_mode !== 'external_qr'

    const fields = `
      <div class="space-y-6">
        <div class="flex items-center gap-4 mb-6">
          <div class="w-12 h-12 rounded-xl bg-success/10 flex items-center justify-center">
            <span class="material-symbols-outlined text-success text-[24px]">payments</span>
          </div>
          <div>
            <h2 class="text-xl font-bold text-foreground">${pm.name}</h2>
            <p class="text-sm text-muted-foreground">${pm.code}</p>
          </div>
        </div>

        <div class="bg-muted border border-line rounded-xl p-4">
          <div class="flex items-center gap-2 mb-3">
            <span class="material-symbols-outlined text-[18px] text-primary">${guide.icon}</span>
            <h3 class="text-sm font-bold text-foreground">${translate("How this method works")}</h3>
          </div>
          <div class="space-y-2 text-sm">
            <p><span class="font-semibold text-foreground">${translate("What it is")}:</span> <span class="text-muted-foreground">${translate(guide.what)}</span></p>
            <p><span class="font-semibold text-foreground">${translate("How customers pay")}:</span> <span class="text-muted-foreground">${translate(guide.how)}</span></p>
            <p><span class="font-semibold text-foreground">${translate("What you do here")}:</span> <span class="text-muted-foreground">${translate(guide.doHere)}</span></p>
          </div>
        </div>

        <div class="grid grid-cols-2 gap-4">
          <div class="space-y-1">
            <label class="text-[10px] font-bold text-muted-foreground uppercase">${translate("Payment Mode")}</label>
            <p class="text-sm text-foreground font-medium">${pm.payment_mode === 'external_qr' ? translate("External QR") : pm.payment_mode}</p>
          </div>
          <div class="space-y-1">
            <label class="text-[10px] font-bold text-muted-foreground uppercase">${translate("Business Type")}</label>
            <p class="text-sm text-foreground font-medium">${pm.business_type}</p>
          </div>
        </div>

        <div class="border-t border-line pt-6 space-y-1">
          <label class="text-[10px] font-bold text-muted-foreground uppercase">${translate("Status")}</label>
          <select name="payment_method_appointment[lifecycle_status]"
            class="w-full px-3 py-2 border border-line rounded-lg bg-card text-sm">
            <option value="active" ${a.lifecycle_status === 'active' ? 'selected' : ''}>${translate("Enabled")}</option>
            <option value="inactive" ${a.lifecycle_status === 'inactive' ? 'selected' : ''}>${translate("Disabled")}</option>
          </select>
        </div>

        ${showBanking ? `
          <div class="border-t border-line pt-6">
            <h3 class="text-sm font-bold text-muted-foreground uppercase tracking-wider mb-4">${translate("Bank Account Configuration")}</h3>
            <p class="text-xs text-muted-foreground mb-4">${translate("Enter your banking details to receive payments via this method.")}</p>
            <div class="grid grid-cols-1 gap-4">
              <div class="space-y-1">
                <label class="text-[10px] font-bold text-muted-foreground uppercase">${translate("Bank Account Number")} <span class="text-danger">*</span></label>
                <input type="text" name="payment_method_appointment[merchant_number]"
                  value="${a.merchant_number || ''}"
                  placeholder="${translate("e.g. 1234567890")}"
                  class="w-full px-3 py-2 border border-line rounded-lg bg-card text-sm">
              </div>
              <div class="space-y-1">
                <label class="text-[10px] font-bold text-muted-foreground uppercase">${translate("Account Holder Name")} <span class="text-xs text-muted-foreground font-normal">(${translate("Optional")})</span></label>
                <input type="text" name="payment_method_appointment[merchant_name]"
                  value="${a.merchant_name || ''}"
                  placeholder="${translate("e.g. Business Name or Individual")}"
                  class="w-full px-3 py-2 border border-line rounded-lg bg-card text-sm">
              </div>
              <div class="space-y-1">
                <label class="text-[10px] font-bold text-muted-foreground uppercase">${translate("Merchant / Terminal ID")} <span class="text-xs text-muted-foreground font-normal">(${translate("Optional")})</span></label>
                <input type="text" name="payment_method_appointment[merchant_id]"
                  value="${a.merchant_id || ''}"
                  placeholder="${translate("e.g. T-1A2B or MID-3C4D")}"
                  class="w-full px-3 py-2 border border-line rounded-lg bg-card text-sm">
              </div>
            </div>
          </div>
        ` : ''}

        <div class="flex justify-end gap-3 pt-2">
          <a href="${Helpers.company_payment_method_appointments_path(companyId)}"
            class="px-4 py-2 text-sm font-medium text-muted-foreground hover:bg-muted rounded-lg cursor-pointer">
            ${translate("Cancel")}
          </a>
          <button type="submit"
            class="px-6 py-2 bg-primary hover:bg-primary/90 text-primary-foreground rounded-lg font-bold text-sm cursor-pointer">
            ${translate("Save Changes")}
          </button>
        </div>
      </div>
    `

    return `
      <div class="p-4 overflow-y-auto">
        ${Helpers.form({
          action: Helpers.company_payment_method_appointment_path(companyId, a.id),
          method: "PATCH",
          attributes: `class="p-6 bg-card rounded-xl border border-line" data-turbo="false"`,
          html: fields
        })}
      </div>
    `
  }
}
