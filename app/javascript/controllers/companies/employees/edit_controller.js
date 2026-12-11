import Companies_LayoutController from "controllers/companies/layout_controller"

// Depends on BE: Companies::EmployeesController#show (JSON), #update,
//   #provision_login and #resend_invitation (owner-only).
// Endpoints: GET /companies/:company_id/employees/:id(.json),
//   PATCH /companies/:company_id/employees/:id,
//   POST /companies/:company_id/employees/:id/provision_login,
//   POST /companies/:company_id/employees/:id/resend_invitation
// Docs: docs/AUTHENTICATION.md §8 (owner-provisioned employee logins)
export default class Companies_Employees_EditController extends Companies_LayoutController {
  /** @type {Employee | null} */
  employee = null

  /** @type {Array<{key: string, name: string, type: string}>} */
  propertyMetadata = []

  async connect() {
    super.connect()

    const recordId = window.location.pathname.split("/")[4]
    const companyId = window.location.pathname.split("/")[2]

    try {
      const response = await fetchJson(`${Helpers.company_employee_path(companyId, recordId)}.json`)
      this.employee = response.employee

      if (this.employee?.category_id) {
        const propertyMapping = currentPropertyMappings().find(m => m.category_id === this.employee.category_id)
        this.propertyMetadata = propertyMapping?.metadata?.properties || []
      }

      poll(() => {
        if (this.hasContentTarget) {
          this.renderContent()
          return true
        }
        return false
      })
    } catch (error) {
      poll(() => {
        if (this.hasContentTarget) {
          this.contentTarget.innerHTML = `<div class="p-8 text-center text-danger">${translate("Failed to load employee.")}</div>`
          return true
        }
        return false
      })
    }
  }

  renderField({ key, name, type, value }) {
    const baseClass = 'w-full px-3 py-2 border border-line rounded-lg bg-card text-sm text-foreground focus:ring-2 focus:ring-primary outline-none placeholder:text-muted-foreground'

    switch (type) {
      case 'boolean':
        return `
          <div class="flex items-center gap-3 py-2">
            <input type="hidden" name="employee[${key}]" value="false">
            <input type="checkbox" name="employee[${key}]" value="true" ${value ? 'checked' : ''}
              class="h-5 w-5 rounded border-line text-primary cursor-pointer">
            <span class="text-sm text-foreground">${name}</span>
          </div>
        `
      case 'integer':
      case 'decimal':
        return `
          <div class="space-y-1">
            <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${name}</label>
            <input type="number" name="employee[${key}]" step="${type === 'decimal' ? '0.01' : '1'}" value="${value ?? ''}"
              class="${baseClass}">
          </div>
        `
      case 'datetime':
        return `
          <div class="space-y-1">
            <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${name}</label>
            <input type="datetime-local" name="employee[${key}]" value="${value ?? ''}"
              class="${baseClass}">
          </div>
        `
      default:
        return `
          <div class="space-y-1">
            <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${name}</label>
            <input type="text" name="employee[${key}]" value="${value ?? ''}"
              class="${baseClass}">
          </div>
        `
    }
  }

  dynamicFieldsHTML() {
    if (this.propertyMetadata.length === 0) return ''

    return `
      <div class="border-t border-line pt-6 mt-6">
        <h3 class="text-sm font-bold text-muted-foreground uppercase tracking-wider mb-4">${translate("Properties")}</h3>
        ${Helpers.sensitiveFieldsFormNoteHTML(this.propertyMetadata, "employees")}
        <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
          ${this.propertyMetadata.map(f => this.renderField({ ...f, value: this.employee?.[f.key] })).join('')}
        </div>
      </div>
    `
  }

  // Visibility only. The server enforces the same rule with
  // Employee#owner_role? before it creates or resends a login.
  isOwner() {
    return currentUser()?.system_role === "company_owner"
  }

  loginAccessHTML() {
    if (!this.isOwner()) return ''

    const user = this.employee?.user

    const body = user ? `
      <div class="space-y-1">
        <p class="text-xs font-medium text-muted-foreground">${translate("Account Email")}</p>
        <p class="text-sm font-semibold text-foreground">${Helpers.escapeHtml(user.email)}</p>
        <p class="text-xs text-muted-foreground">
          ${translate("This employee signs in with this account.")} ${translate("The password setup link expires in 15 minutes.")}
        </p>
      </div>
      <button type="button"
        data-action="click->${this.identifier}#resendInvitation"
        class="inline-flex items-center px-4 py-2 border border-line rounded-lg text-sm font-semibold text-foreground hover:bg-muted transition-colors cursor-pointer">
        ${translate("Resend invitation email")}
      </button>
    ` : `
      <div class="space-y-1">
        <p class="text-sm font-semibold text-foreground">${translate("No login linked")}</p>
        <p class="text-xs text-muted-foreground">${translate("This employee cannot sign in.")}</p>
      </div>
      <button type="button"
        data-action="click->${this.identifier}#openCreateLoginModal"
        class="inline-flex items-center px-4 py-2 bg-primary hover:bg-primary/90 text-primary-foreground rounded-lg text-sm font-semibold transition-colors cursor-pointer">
        ${translate("Create login")}
      </button>
    `

    return `
      <div class="mt-4 p-6 bg-card rounded-xl border border-line">
        <div class="flex flex-col gap-4 sm:flex-row sm:items-start sm:justify-between">
          <div class="space-y-3">
            <h3 class="text-sm font-bold text-muted-foreground uppercase tracking-wider">${translate("Login access")}</h3>
            ${body}
          </div>
        </div>
      </div>
    `
  }

  openCreateLoginModal() {
    const employee = this.employee
    const typedEmail = this.element.querySelector('input[name="employee[email]"]')?.value
    const email = typedEmail || employee?.email || ''

    const modalHTML = `
      <div class="p-6 space-y-4 bg-card rounded-xl border border-line">
        <div class="space-y-1">
          <h2 class="text-xl font-bold text-foreground">${translate("Create login")}</h2>
          <p class="text-sm text-muted-foreground">
            ${translate("The employee signs in with this email. We send a password setup link that expires in 15 minutes.")}
          </p>
        </div>

        ${form({
          action: Helpers.provision_login_company_employee_path(currentCompany().id, employee.id),
          method: "POST",
          attributes: `data-action="submit->${this.identifier}#handleCreateLoginSubmit"`,
          html: `
            <div class="space-y-1">
              <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${translate("Email")}</label>
              <input type="email" name="email" required value="${Helpers.escapeHtml(email)}" placeholder="name@example.com"
                class="w-full px-3 py-2 border border-line rounded-lg bg-card text-sm text-foreground focus:ring-2 focus:ring-primary outline-none placeholder:text-muted-foreground">
            </div>
            <div class="flex justify-end gap-3 pt-4">
              <button type="button" data-action="click->${this.identifier}#closeLoginModal"
                class="px-4 py-2 text-sm font-medium text-muted-foreground hover:bg-muted rounded-lg transition-colors cursor-pointer">
                ${translate("Cancel")}
              </button>
              <button type="submit"
                class="px-6 py-2 bg-primary hover:bg-primary/90 text-primary-foreground rounded-lg font-bold text-sm transition-colors cursor-pointer">
                ${translate("Send invitation")}
              </button>
            </div>
          `
        })}
      </div>
    `

    openModal({ html: modalHTML, target: this.element })
  }

  closeLoginModal() {
    closeModal()
  }

  async handleCreateLoginSubmit(event) {
    event.preventDefault()

    const formElement = event.target
    const submitButton = formElement.querySelector('button[type="submit"]')
    if (submitButton) submitButton.disabled = true

    try {
      const response = await fetchJson(
        Helpers.provision_login_company_employee_path(currentCompany().id, this.employee.id),
        { method: "POST", body: new FormData(formElement) }
      )

      closeModal()
      reloadThenToast({ type: "success", message: response.message })
    } catch (error) {
      toast({
        type: "error",
        message: error.errors?.join(", ") || translate("Failed to send invitation")
      })
      if (submitButton) submitButton.disabled = false
    }
  }

  async resendInvitation(event) {
    const button = event.currentTarget
    button.disabled = true

    try {
      const response = await fetchJson(
        Helpers.resend_invitation_company_employee_path(currentCompany().id, this.employee.id),
        { method: "POST" }
      )
      toast({ type: "success", message: response.message })
    } catch (error) {
      toast({
        type: "error",
        message: error.errors?.join(", ") || translate("Failed to send invitation")
      })
    } finally {
      button.disabled = false
    }
  }

  contentHTML() {
    const e = this.employee
    if (!e) return `<div class="p-8 text-center">${translate("Employee not found.")}</div>`
    const companyId = window.location.pathname.split("/")[2]
    const branchFilter = currentBranches()
    const typeOptions = (ENUMS?.employee?.business_types || [
      { name: translate("Full Time"), value: "full_time" },
      { name: translate("Part Time"), value: "part_time" },
      { name: translate("Contractor"), value: "contractor" },
      { name: translate("Intern"), value: "intern" }
    ]).filter(t => t.value !== 'owner').map(t =>
      `<option value="${t.value}" ${t.value === e.business_type ? 'selected' : ''}>${t.name}</option>`
    ).join('')
    const workflowOptions = (ENUMS?.employee?.workflow_statuses || [
      { name: translate("Draft"), value: "draft" },
      { name: translate("Pending"), value: "pending" },
      { name: translate("Active"), value: "active" },
      { name: translate("Inactive"), value: "inactive" }
    ]).map(t =>
      `<option value="${t.value}" ${t.value === e.workflow_status ? 'selected' : ''}>${t.name}</option>`
    ).join('')

    const fields = `
      <div class="space-y-6">
        <h2 class="text-xl font-bold text-foreground">${translate("Edit Employee")}</h2>
        <p class="text-sm text-muted-foreground">${e.name}</p>

        <div class="grid grid-cols-2 gap-4">
          <div class="col-span-2 space-y-1">
            <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${translate("Full Name")}</label>
            <input type="text" name="employee[name]" value="${e.name || ''}" required
              class="w-full px-3 py-2 border border-line rounded-lg bg-card text-sm text-foreground focus:ring-2 focus:ring-primary outline-none placeholder:text-muted-foreground">
          </div>

          <div class="col-span-2 space-y-1">
            <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${translate("Work Email")}</label>
            <input type="email" name="employee[email]" value="${Helpers.escapeHtml(e.email || '')}" placeholder="name@example.com"
              class="w-full px-3 py-2 border border-line rounded-lg bg-card text-sm text-foreground focus:ring-2 focus:ring-primary outline-none placeholder:text-muted-foreground">
            <p class="text-xs text-muted-foreground">${translate("This is the employee's work email. The login email is managed separately.")}</p>
          </div>

          <div class="col-span-2 space-y-1">
            <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${translate("Description")}</label>
            <textarea name="employee[description]" rows="2"
              class="w-full px-3 py-2 border border-line rounded-lg bg-card text-sm text-foreground focus:ring-2 focus:ring-primary outline-none placeholder:text-muted-foreground">${e.description || ''}</textarea>
          </div>

          <div class="space-y-1">
            <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${translate("Employment Type")}</label>
            <select name="employee[business_type]"
              class="w-full px-3 py-2 border border-line rounded-lg bg-card text-sm text-foreground focus:ring-2 focus:ring-primary outline-none">
              ${typeOptions}
            </select>
          </div>

          <div class="space-y-1">
            <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${translate("Status")}</label>
            <select name="employee[workflow_status]"
              class="w-full px-3 py-2 border border-line rounded-lg bg-card text-sm text-foreground focus:ring-2 focus:ring-primary outline-none">
              ${workflowOptions}
            </select>
          </div>

          <div class="space-y-1">
            <div class="flex items-center justify-between gap-2">
              <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${translate("Branch")}</label>
              ${newRecordLink(currentCompany().id, "branch")}
            </div>
            <select name="employee[branch_id]"
              class="w-full px-3 py-2 border border-line rounded-lg bg-card text-sm text-foreground focus:ring-2 focus:ring-primary outline-none">
              <option value="">${translate("Select Branch")}</option>
              ${branchFilter.map(b => `<option value="${b.id}" ${b.id === e.branch_id ? 'selected' : ''}>${b.name}</option>`).join('')}
            </select>
          </div>

          <div class="space-y-1">
            <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${translate("Category")}</label>
            <input type="text" value="${(currentCategories().find(c => c.id === e.category_id) || {}).name || ''}" disabled
              class="w-full px-3 py-2 border border-line rounded-lg bg-muted/40 text-sm text-muted-foreground">
            <input type="hidden" name="employee[category_id]" value="${e.category_id}">
          </div>
        </div>

        ${this.dynamicFieldsHTML()}

        <div class="flex justify-end gap-3 pt-2">
          <a href="${Helpers.company_employee_path(companyId, e.id)}"
            class="px-4 py-2 text-sm font-medium text-muted-foreground hover:bg-muted rounded-lg transition-colors cursor-pointer">
            ${translate("Cancel")}
          </a>
          <button type="submit"
            class="px-6 py-2 bg-primary hover:bg-primary/90 text-primary-foreground rounded-lg font-bold text-sm transition-colors cursor-pointer">
            ${translate("Save Changes")}
          </button>
        </div>
      </div>
    `

    return `
      <div class="p-4 overflow-y-auto">
        ${form({
          action: Helpers.company_employee_path(companyId, e.id),
          method: "PATCH",
          attributes: `class="p-6 bg-card rounded-xl border border-line" data-turbo="false" novalidate`,
          html: fields
        })}
        ${this.loginAccessHTML()}
      </div>
    `
  }
}
