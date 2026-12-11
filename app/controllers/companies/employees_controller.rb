# app/controllers/companies/employees_controller.rb
#
# Employees dashboard API (Shell-First). index supports the same TableConfig-driven
# dynamic search/filter as Products (?q= / ?filters[key]= → Meilisearch via
# Employees::SearchQueryService; plain DB path otherwise). The search path chains on
# the kept scope, so discarded employees never resurface.
# Serves Stimulus: Companies_Employees_IndexController (index JSON incl. q/filters passthrough),
#                  Companies_Employees_NewController|ShowController|EditController
# Endpoints: GET /companies/:company_id/employees(.json) + nested CRUD
#   (create also accepts employee[create_login] / employee[role_id] as virtual,
#   owner-only params), POST .../employees/:id/provision_login,
#   POST .../employees/:id/resend_invitation — see config/routes.rb
# Docs: docs/DYNAMIC_TABLE.md §2.5, docs/MEILISEARCH.md, docs/AUTHENTICATION.md §8
class Companies::EmployeesController < Companies::ApplicationController
  def index
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json do
        scope = current_company.employees.kept.includes(:user, :branch)
        scope = scope.where(category_id: params[:category_id]) if params[:category_id].present?
        scope = scope.where(branch_id: params[:branch_id]) if params[:branch_id].present?

        search = Employees::SearchQueryService.new(company: current_company, params: params)
        scope = scope.where(id: search.record_ids).in_order_of(:id, search.record_ids) if search.active?

        @pagy, @employees_results = pagy(:offset, scope, jsonapi: true)

        render json: {
          employees: format_employees(@employees_results),
          pagination: @pagy.data_hash
        }
      end
    end
  end

  def show
    employee = current_company.employees.find(params[:id])

    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json { render json: { employee: format_employee(employee) } }
    end
  end

  def new
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json { render json: {} }
    end
  end

  def edit
    employee = current_company.employees.find(params[:id])

    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json { render json: { employee: format_employee(employee, mask_sensitive: false) } }
    end
  end

  def create
    employee = Employees::CreateService.call(
      company: current_company,
      attributes: create_employee_params,
      actor_employee: current_employee,
      role_id: params.dig(:employee, :role_id),
      create_login: params.dig(:employee, :create_login)
    )

    message = if employee.user_id.present?
      "Employee created. A password setup email was sent to #{employee.user.email}."
    else
      "Employee created successfully."
    end

    respond_to do |format|
      format.html { redirect_to company_employee_path(current_company, employee), notice: message }
      format.json { render json: { employee: { id: employee.id }, message: message }, status: :created }
    end
  rescue ActiveRecord::RecordInvalid => e
    render_employee_errors(e.record.errors.full_messages)
  rescue Employees::Error => e
    render_employee_errors([ e.message ])
  end

  def update
    employee = current_company.employees.find(params[:id])

    if employee.update(update_employee_params)
      redirect_to company_employee_path(current_company, employee), notice: "Employee updated successfully."
    else
      redirect_to edit_company_employee_path(current_company, employee),
        alert: employee.errors.full_messages.to_sentence
    end
  end

  # Owner-only: create a login for an employee that was created without one.
  # The login email is separate from the employee's Work Email so a mistyped
  # or missing employee email never blocks account provisioning.
  def provision_login
    employee = current_company.employees.find(params[:id])

    Employees::CreateLoginService.new(
      employee: employee,
      actor_employee: current_employee,
      email: params[:email]
    ).call

    message = "Invitation email sent to #{employee.reload.user.email}."

    respond_to do |format|
      format.html { redirect_to edit_company_employee_path(current_company, employee), notice: message }
      format.json do
        render json: {
          message: message,
          user: { id: employee.user.id, email: employee.user.email }
        }
      end
    end
  rescue ActiveRecord::RecordInvalid => e
    render_login_errors(e.record.errors.full_messages, employee)
  rescue Employees::Error => e
    render_login_errors([ e.message ], employee)
  end

  # Owner-only: resend the password setup email for an existing login. Each
  # send generates a fresh 15-minute link; older links remain valid until their
  # own expiry and are invalidated once the password is set.
  def resend_invitation
    employee = current_company.employees.find(params[:id])
    raise Employees::Error, "No login is linked to this employee." if employee.user.nil?

    UserMailer.with(user: employee.user, company: current_company).invitation_instructions.deliver_later
    message = "Invitation email sent to #{employee.user.email}."

    respond_to do |format|
      format.html { redirect_to edit_company_employee_path(current_company, employee), notice: message }
      format.json { render json: { message: message } }
    end
  rescue Employees::Error => e
    respond_to do |format|
      format.html { redirect_to edit_company_employee_path(current_company, employee), alert: e.message }
      format.json { render json: { errors: [ e.message ] }, status: :unprocessable_content }
    end
  end

  def destroy
    employee = current_company.employees.find(params[:id])

    respond_to do |format|
      format.json do
        if employee.discard!
          render json: { message: "Employee deleted successfully!" }
        else
          render json: { errors: employee.errors.full_messages }, status: :unprocessable_content
        end
      end
    end
  rescue ActiveRecord::RecordNotFound
    render json: { status: "error", message: "Employee not found" }, status: :not_found
  rescue Discard::RecordNotDiscarded => e
    render json: { errors: [ e.message ] }, status: :unprocessable_content
  end

  private

  def render_employee_errors(errors)
    respond_to do |format|
      format.html { redirect_to new_company_employee_path(current_company), alert: errors.to_sentence }
      format.json { render json: { errors: errors }, status: :unprocessable_content }
    end
  end

  def render_login_errors(errors, employee)
    respond_to do |format|
      format.html { redirect_to edit_company_employee_path(current_company, employee), alert: errors.to_sentence }
      format.json { render json: { errors: errors }, status: :unprocessable_content }
    end
  end

  def create_employee_params
    property_keys = (1..5).map { |i| "property_string_#{i}" } +
                    (1..10).map { |i| "property_integer_#{i}" } +
                    (1..5).map { |i| "property_decimal_#{i}" } +
                    (1..5).map { |i| "property_boolean_#{i}" } +
                    (1..5).map { |i| "property_datetime_#{i}" }

    params.require(:employee).permit(
      :name,
      :email,
      :description,
      :business_type,
      :branch_id,
      :workflow_status,
      :category_id,
      *property_keys
    )
  end

  def update_employee_params
    property_keys = (1..5).map { |i| "property_string_#{i}" } +
                    (1..10).map { |i| "property_integer_#{i}" } +
                    (1..5).map { |i| "property_decimal_#{i}" } +
                    (1..5).map { |i| "property_boolean_#{i}" } +
                    (1..5).map { |i| "property_datetime_#{i}" }

    params.require(:employee).permit(
      :name,
      :email,
      :description,
      :business_type,
      :branch_id,
      :workflow_status,
      :category_id,
      *property_keys
    )
  end

  def format_employee(employee, mask_sensitive: true)
    hash = employee.as_json(only: [
      :id, :name, :description, :code, :branch_id, :category_id,
      :business_type, :lifecycle_status, :workflow_status, :phone_number,
      :email, :created_at, :updated_at,
      :property_string_1, :property_string_2, :property_string_3, :property_string_4, :property_string_5,
      :property_integer_1, :property_integer_2, :property_integer_3, :property_integer_4, :property_integer_5,
      :property_integer_6, :property_integer_7, :property_integer_8, :property_integer_9, :property_integer_10,
      :property_decimal_1, :property_decimal_2, :property_decimal_3, :property_decimal_4, :property_decimal_5,
      :property_boolean_1, :property_boolean_2, :property_boolean_3, :property_boolean_4, :property_boolean_5,
      :property_datetime_1, :property_datetime_2, :property_datetime_3, :property_datetime_4, :property_datetime_5
    ]).merge(
      user: employee.user && {
        id: employee.user.id,
        email: employee.user.email,
        name: employee.user.name,
        avatar: employee.user.avatar,
        first_name: employee.user.first_name,
        last_name: employee.user.last_name,
        system_role: employee.user.system_role,
        phone_number: employee.user.phone_number,
        username: employee.user.username
      },
      branch: employee.branch&.as_json(only: [ :id, :name ]),
      category: employee.category&.as_json(only: [ :id, :name ]),
      roles: employee.roles.map { |r| { id: r.id, name: r.name } },
      departments: employee.departments.map { |d| { id: d.id, name: d.name } }
    )
    mask_sensitive ? employee.masked_property_values(hash, allowed: sensitive_fields_allowed?(employee)) : hash
  end

  def format_employees(employees)
    employees.map { |employee| format_employee(employee) }
  end
end
