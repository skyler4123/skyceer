import Companies_LayoutController from "controllers/companies/layout_controller"

// Depends on BE: Companies::EmployeesController#new (GET shell) + #create
//   (POST /companies/:company_id/employees; JSON when submitted via fetchJson).
// Endpoints: GET /companies/:company_id/employees/new, POST /companies/:company_id/employees
// Docs: docs/AUTHENTICATION.md §8 (owner-provisioned employee logins)
export default class Companies_Employees_NewController extends Companies_LayoutController {
  /** @type {string | null} */
  categoryId = null

  /** @type {Array<{key: string, name: string, type: string}>} */
  propertyMetadata = []

  connect() {
    super.connect()

    this.categoryId = new URLSearchParams(window.location.search).get('category_id') || this.defaultFilterCategory()?.id || null

    const propertyMapping = currentPropertyMappings().find(m => m.category_id === this.categoryId)
    this.propertyMetadata = propertyMapping?.metadata?.properties || []

    poll(() => {
      if (this.hasContentTarget) {
        this.renderContent()
        return true
      }
      return false
    })
  }

  employeesCategories() {
    return currentCategories().filter(c => c.resource_name === "employees")
  }

  defaultFilterCategory() {
    return this.employeesCategories()[0]
  }

  // Visibility only. The server enforces the same rule with
  // Employee#owner_role? before it provisions a login or grants a role.
  isOwner() {
    return currentUser()?.system_role === "company_owner"
  }

  assignableRoles() {
    return (currentCompany()?.roles || []).filter(role => role.name !== "owner")
  }

  roleOptionsHTML() {
    const roles = this.assignableRoles()

    if (roles.length === 0) {
      return `<option value="">${translate("No roles available")}</option>`
    }

    return `
      <option value="">${translate("No role")}</option>
      ${roles.map(role => `<option value="${role.id}">${Helpers.escapeHtml(role.name)}</option>`).join('')}
    `
  }

  renderField({ key, name, type }) {
    const baseClass = 'w-full px-3 py-2 border border-line rounded-lg bg-card text-sm text-foreground focus:ring-2 focus:ring-primary outline-none placeholder:text-muted-foreground'

    switch (type) {
      case 'boolean':
        return `
          <div class="flex items-center gap-3 py-2">
            <input type="hidden" name="employee[${key}]" value="false">
            <input type="checkbox" name="employee[${key}]" value="true"
              class="h-5 w-5 rounded border-line text-primary cursor-pointer">
            <span class="text-sm text-foreground">${name}</span>
          </div>
        `
      case 'integer':
      case 'decimal':
        return `
          <div class="space-y-1">
            <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${name}</label>
            <input type="number" name="employee[${key}]" step="${type === 'decimal' ? '0.01' : '1'}" placeholder="${name}"
              class="${baseClass}">
          </div>
        `
      case 'datetime':
        return `
          <div class="space-y-1">
            <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${name}</label>
            <input type="datetime-local" name="employee[${key}]"
              class="${baseClass}">
          </div>
        `
      default:
        return `
          <div class="space-y-1">
            <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${name}</label>
            <input type="text" name="employee[${key}]" placeholder="${name}"
              class="${baseClass}">
          </div>
        `
    }
  }

  dynamicFieldsHTML() {
    if (this.propertyMetadata.length === 0) return ''

    return `
      <div class="border-t border-line pt-6">
        <h3 class="text-sm font-bold text-muted-foreground uppercase tracking-wider mb-4">${translate("Properties")}</h3>
        ${Helpers.sensitiveFieldsFormNoteHTML(this.propertyMetadata, "employees")}
        <div class="grid grid-cols-2 gap-4">
          ${this.propertyMetadata.map(f => this.renderField(f)).join('')}
        </div>
      </div>
    `
  }

  onCategoryChange(event) {
    this.categoryId = event.target.value

    const propertyMapping = currentPropertyMappings().find(m => m.category_id === this.categoryId)
    this.propertyMetadata = propertyMapping?.metadata?.properties || []

    const dynamicDiv = this.element.querySelector('#dynamic-fields')
    if (dynamicDiv) {
      dynamicDiv.innerHTML = this.dynamicFieldsHTML()
    }
  }

  toggleLoginFields(event) {
    const emailInput = this.element.querySelector('input[name="employee[email]"]')
    if (!emailInput) return

    emailInput.required = event.target.checked
    if (event.target.checked) emailInput.focus()
  }

  async handleSubmit(event) {
    event.preventDefault()

    const formElement = event.target
    const submitButton = formElement.querySelector('button[type="submit"]')
    if (submitButton) submitButton.disabled = true

    try {
      const response = await fetchJson(Helpers.create_company_employees_path(currentCompany().id), {
        method: "POST",
        body: new FormData(formElement)
      })

      navigateThenToast(Helpers.company_employee_path(currentCompany().id, response.employee.id), {
        type: "success",
        message: response.message
      })
    } catch (error) {
      toast({
        type: "error",
        message: error.errors?.join(", ") || translate("Failed to create employee")
      })
      if (submitButton) submitButton.disabled = false
    }
  }

  contentHTML() {
    const categoryFilter = this.employeesCategories()
    const branchFilter = currentBranches()
    const owner = this.isOwner()
    const typeOptions = (ENUMS?.employee?.business_types || [
      { name: translate("Full Time"), value: "full_time" },
      { name: translate("Part Time"), value: "part_time" },
      { name: translate("Contractor"), value: "contractor" },
      { name: translate("Intern"), value: "intern" }
    ]).filter(t => t.value !== 'owner').map(t =>
      `<option value="${t.value}">${t.name}</option>`
    ).join('')

    const roleField = owner ? `
      <div class="space-y-1">
        <div class="flex items-center justify-between gap-2">
          <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${translate("Role")}</label>
          <a href="${Helpers.company_roles_path(currentCompany().id)}" class="text-[10px] font-semibold text-primary hover:underline cursor-pointer">
            ${translate("Manage roles")}
          </a>
        </div>
        <select name="employee[role_id]"
          class="w-full px-3 py-2 border border-line rounded-lg bg-card text-sm text-foreground focus:ring-2 focus:ring-primary outline-none">
          ${this.roleOptionsHTML()}
        </select>
        <p class="text-xs text-muted-foreground">${translate("Optional. The role decides which pages this employee can use.")}</p>
      </div>
    ` : ''

    const loginPanel = owner ? `
      <div class="border border-line rounded-xl bg-background/40 p-4 space-y-3">
        <div class="flex items-start gap-3">
          <input type="hidden" name="employee[create_login]" value="0">
          <input type="checkbox" id="create-login" name="employee[create_login]" value="1"
            data-action="change->${this.identifier}#toggleLoginFields"
            class="mt-0.5 h-5 w-5 rounded border-line text-primary cursor-pointer">
          <div class="space-y-1">
            <label for="create-login" class="text-sm font-semibold text-foreground cursor-pointer">
              ${translate("Create a login for this employee")}
            </label>
            <p class="text-xs text-muted-foreground">
              ${translate("The employee signs in with this email. We send a password setup link that expires in 15 minutes.")}
            </p>
          </div>
        </div>
      </div>
    ` : `
      <p class="text-xs text-muted-foreground border border-line rounded-xl bg-background/40 p-4">
        ${translate("Only the company owner can create logins or assign roles.")}
      </p>
    `

    const fields = `
      <div class="space-y-6">
        <h2 class="text-xl font-bold text-foreground">${translate("New Employee")}</h2>

        <div class="space-y-1">
          <div class="flex items-center justify-between">
            <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${translate("Category")}</label>
            ${newCategoryLink(currentCompany().id, "employees")}
          </div>
          <select
            name="employee[category_id]"
            data-action="change->${this.identifier}#onCategoryChange"
            class="w-full px-3 py-2 border border-line rounded-lg bg-card text-sm text-foreground focus:ring-2 focus:ring-primary outline-none"
          >
            ${selectOptionsHTML(cloneNewKey(categoryFilter, "id", "value"), this.categoryId)}
          </select>
        </div>

        <div class="grid grid-cols-2 gap-4">
          <div class="col-span-2 space-y-1">
            <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${translate("Full Name")}</label>
            <input type="text" name="employee[name]" required placeholder="${translate("e.g. John Doe")}"
              class="w-full px-3 py-2 border border-line rounded-lg bg-card text-sm text-foreground focus:ring-2 focus:ring-primary outline-none placeholder:text-muted-foreground">
          </div>

          <div class="col-span-2 space-y-1">
            <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${translate("Work Email")}</label>
            <input type="email" name="employee[email]" placeholder="name@example.com"
              class="w-full px-3 py-2 border border-line rounded-lg bg-card text-sm text-foreground focus:ring-2 focus:ring-primary outline-none placeholder:text-muted-foreground">
            <p class="text-xs text-muted-foreground">${translate("Used as the login email when Create a login is checked.")}</p>
          </div>

          <div class="space-y-1">
            <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${translate("Employment Type")}</label>
            <select name="employee[business_type]"
              class="w-full px-3 py-2 border border-line rounded-lg bg-card text-sm text-foreground focus:ring-2 focus:ring-primary outline-none">
              ${typeOptions}
            </select>
          </div>

          ${roleField}

          <div class="space-y-1">
            <div class="flex items-center justify-between gap-2">
              <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${translate("Branch")}</label>
              ${newRecordLink(currentCompany().id, "branch")}
            </div>
            <select name="employee[branch_id]"
              class="w-full px-3 py-2 border border-line rounded-lg bg-card text-sm text-foreground focus:ring-2 focus:ring-primary outline-none">
              <option value="">${translate("Select Branch")}</option>
              ${branchFilter.map(b => `<option value="${b.id}">${b.name}</option>`).join('')}
            </select>
          </div>

          <div class="col-span-2 space-y-1">
            <label class="text-[10px] font-bold text-muted-foreground uppercase tracking-wider">${translate("Description")}</label>
            <textarea name="employee[description]" rows="3"
              class="w-full px-3 py-2 border border-line rounded-lg bg-card text-sm text-foreground focus:ring-2 focus:ring-primary outline-none placeholder:text-muted-foreground"></textarea>
          </div>
        </div>

        ${loginPanel}

        <div id="dynamic-fields">
          ${this.dynamicFieldsHTML()}
        </div>

        <div class="flex justify-end pt-6 border-t border-line">
          <button type="submit"
            class="px-6 py-2 bg-primary hover:bg-primary/90 text-primary-foreground rounded-lg font-bold text-sm transition-colors cursor-pointer">
            ${translate("Save Employee")}
          </button>
        </div>
      </div>
    `

    return `
      <div class="p-4 overflow-y-auto">
        <div class="">
          ${form({
            action: Helpers.create_company_employees_path(currentCompany().id),
            method: "POST",
            attributes: `class="p-6 bg-card rounded-xl border border-line" data-turbo="false" data-action="submit->${this.identifier}#handleSubmit"`,
            html: fields
          })}
        </div>
      </div>
    `
  }
}
