# Roles-only init for business types without a dedicated init service
# (restaurant, education, fitness — see Company::business_type). Those
# companies get no seeded categories/workflows; they still receive the owner
# role, the neutral tax code, operation defaults, and payment-method
# appointments from Seed::InitService / Company#initialize_company.
#
# Starter set is the universal one shared with the typed init services:
# Manager/Admin run operations, Security is the physical guard role,
# Accountant owns billing/payroll writes (never deletes), WarehouseKeeper
# owns stock movements. Least-privilege per docs/PERSONAL_DATA_PROTECTION.md:
# Security holds no Patient/Payroll/Invoice/Employee access.
class Seed::GenericInitService
  GENERIC_INIT_ROLES = [
    :Manager, :Admin, :Security, :Accountant, :WarehouseKeeper
  ].freeze

  def self.call(company:)
    new(company:).call
  end

  def initialize(company:)
    @company = company
  end

  def call
    create_roles
    create_default_notification_tags
    configure_generic_permissions
  end

  private

  def create_roles
    GENERIC_INIT_ROLES.each do |role_name|
      Seed::RoleService.create(
        company: @company,
        name: role_name,
        description: "#{role_name} role for #{@company.name}"
      )
    end
  end

  def create_default_notification_tags
    Seed::NotificationTagService.create_defaults!(company: @company)
  end

  def configure_generic_permissions
    create_all_crud_policies
    assign_policies_to_roles
  end

  def create_all_crud_policies
    crud_actions = %w[create read update delete]

    @company.resource_names.each do |resource|
      crud_actions.each do |action|
        create_policy(resource: resource, action: action)
      end
    end
  end

  def create_policy(resource:, action:)
    policy_name = "Can #{action} #{resource}"
    Policy.find_or_create_by!(
      name: policy_name,
      company: @company,
      resource: resource,
      action: action
    ) do |p|
      p.description = "Allows #{action} operations on #{resource}"
      p.business_type = :operational
      p.lifecycle_status = :active
    end
  end

  def assign_policies_to_roles
    full_crud = { create: true, read: true, update: true, delete: true }
    manager_like = {
      "KpiConfig" => { read: true },
      "Product" => full_crud,
      "Operation" => full_crud,
      "ShiftTemplate" => full_crud,
      "ScheduledShift" => full_crud,
      "AttendanceConfig" => full_crud,
      "AttendanceLog" => { read: true },
      "AttendanceConfigLog" => { read: true },
      "EventConfigLog" => { read: true },
      "TableConfigLog" => { read: true },
      "PermissionLog" => { read: true },
      "AttendanceDay" => { read: true },
      "AttendanceRequest" => { create: true, read: true, update: true, delete: true },
      "AttendanceMonth" => { read: true },
      "Payroll" => full_crud,
      "Brand" => full_crud,
      "Policy" => { read: true },
      "CompanyPaymentMethodAppointment" => { read: true, update: true },
      "Exam" => full_crud,
      "Question" => full_crud,
      "Course" => full_crud,
      "Student" => full_crud,
      "Membership" => full_crud,
      "Customer" => full_crud,
      "Order" => full_crud,
      "Invoice" => full_crud,
      "Transaction" => full_crud,
      "Employee" => full_crud,
      "Facility" => full_crud,
      "Service" => full_crud,
      "Branch" => full_crud,
      "Department" => full_crud,
      "EmployeeGroup" => full_crud,
      "Category" => full_crud,
      "PropertyMapping" => full_crud,
      "TableConfig" => full_crud,
      "Stock" => full_crud,
      "Supplier" => full_crud,
      "Warehouse" => full_crud,
      "StockExport" => full_crud,
      "StockImport" => full_crud,
      "StockTransfer" => full_crud,
      "StockPending" => full_crud,
      "Event" => full_crud,
      "EventConfig" => full_crud,
      "Notification" => full_crud,
      "NotificationTag" => full_crud,
      "Purchase" => full_crud,
      "PurchaseItem" => full_crud,
      "Refund" => full_crud,
      "DiscountGroup" => full_crud,
      "Discount" => full_crud,
      "CompanyTicket" => full_crud,
      "CompanyTicketComment" => full_crud,
      "CompanyTicketLog" => full_crud,
      "Ticket" => full_crud,
      "TicketComment" => full_crud,
      "TicketLog" => full_crud,
      "Document" => full_crud,
      "CompanySetting" => { create: true, read: true, update: false, delete: true }, # owner-only update (see CompanySettingsPolicy)
      "Dashboard" => { create: true, read: true, update: false, delete: true }, # owner-only update (see DashboardsPolicy)
      "Analytic" => { create: true, read: true, update: false, delete: true } # owner-only update (see AnalyticsPolicy)
    }
    frontline_base = {
      "Operation" => { read: true },
      "Notification" => { read: true },
      "NotificationTag" => { read: true },
      "CompanyTicket" => { create: true, read: true, update: true, delete: false },
      "CompanyTicketComment" => { create: true, read: true, update: false, delete: false },
      "CompanyTicketLog" => { read: true },
      "Ticket" => { create: true, read: true, update: true, delete: false },
      "TicketComment" => { create: true, read: true, update: false, delete: false },
      "TicketLog" => { read: true },
      "AttendanceRequest" => { create: true, read: true, update: false, delete: false }
    }
    role_definitions = {
      Manager: manager_like,
      Admin: manager_like,
      Security: frontline_base,
      Accountant: frontline_base.merge(
        "AttendanceLog" => { read: true },
        "AttendanceDay" => { read: true },
        "AttendanceMonth" => { read: true },
        "Policy" => { read: true },
        "Invoice" => { create: true, read: true, update: true, delete: false },
        "Transaction" => { create: true, read: true, update: true, delete: false },
        "Refund" => { create: true, read: true, update: true, delete: false },
        "Payroll" => { create: true, read: true, update: true, delete: false },
        "Order" => { read: true },
        "Customer" => { read: true },
        "Patient" => { read: true },
        "Product" => { read: true },
        "Service" => { read: true },
        "Purchase" => { read: true },
        "Employee" => { read: true }
      ),
      WarehouseKeeper: frontline_base.merge(
        "Warehouse" => { read: true },
        "Stock" => { create: true, read: true, update: true, delete: false },
        "StockTransfer" => { create: true, read: true, update: true, delete: false },
        "StockImport" => { create: true, read: true, update: true, delete: false },
        "StockExport" => { create: true, read: true, update: true, delete: false },
        "StockAdjustment" => { create: true, read: true, update: true, delete: false },
        "StockPending" => { read: true, update: true },
        "Product" => { read: true },
        "Supplier" => { read: true },
        "Purchase" => { read: true },
        "PurchaseItem" => { read: true }
      )
    }

    role_definitions.each do |role_name, resources|
      role = Role.find_by(name: role_name, company: @company)
      next unless role

      resources.each do |resource_name, actions_hash|
        %w[create read update delete].each do |action|
          is_active = actions_hash[action.to_sym]
          policy = Policy.find_by!(company: @company, resource: resource_name, action: action)
          appointment = PolicyRoleAppointment.find_or_create_by!(
            company: @company,
            policy: policy,
            role: role
          )
          appointment.update!(workflow_status: is_active ? :active : :inactive)
        end
      end
    end
  end
end
