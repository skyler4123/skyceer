require "rails_helper"

# Page Help content contract (docs/PAGE_HELP.md §8).
# Mechanism (open, outside click, Esc, focus) is proven once in
# spec/features/companies/company_tickets/index_spec.rb; this file proves the
# copy and links of every covered page.

# One row per covered page. `purpose` must match PAGE_HELP exactly (English).
# `links` maps the English link label to its expected Rails path.
PAGE_HELP_PAGES = {
  "company_tickets" => {
    path: ->(c) { company_company_tickets_path(c) },
    purpose: "Ask Skyceer support for help and track every request until it is resolved.",
    links: {
      "New Ticket" => ->(c) { new_company_company_ticket_path(c) },
      "Browse FAQ" => ->(c) { company_faq_path(c) }
    }
  },
  "branches" => {
    path: ->(c) { company_branches_path(c) },
    purpose: "Create the selling and service locations your company operates from.",
    links: {
      "Departments" => ->(c) { company_departments_path(c) },
      "Warehouses" => ->(c) { company_warehouses_path(c) }
    }
  },
  "brands" => {
    path: ->(c) { company_brands_path(c) },
    purpose: "Group the products you sell under brands and filter the catalog by brand.",
    links: {
      "Products" => ->(c) { company_products_path(c) },
      "Categories" => ->(c) { company_categories_path(c) }
    }
  },
  "customer_profiles" => {
    path: ->(c) { company_customer_profiles_path(c) },
    purpose: "Keep detailed customer information in buckets that do not bloat the customer record.",
    links: {
      "Customers" => ->(c) { company_customers_path(c) },
      "Customer Subprofiles" => ->(c) { company_customer_subprofiles_path(c) }
    }
  },
  "customers" => {
    path: ->(c) { company_customers_path(c) },
    purpose: "Store the people and organisations you sell to, with contacts and history.",
    links: {
      "Orders" => ->(c) { company_orders_path(c) },
      "Invoices" => ->(c) { company_invoices_path(c) }
    }
  },
  "customer_subprofiles" => {
    path: ->(c) { company_customer_subprofiles_path(c) },
    purpose: "Add a second layer of customer detail for a specific domain or service.",
    links: {
      "Customer Profiles" => ->(c) { company_customer_profiles_path(c) },
      "Customers" => ->(c) { company_customers_path(c) }
    }
  },
  "departments" => {
    path: ->(c) { company_departments_path(c) },
    purpose: "Group employees into the departments your company is organised by.",
    links: {
      "Employees" => ->(c) { company_employees_path(c) },
      "Employee Groups" => ->(c) { company_employee_groups_path(c) }
    }
  },
  "documents" => {
    path: ->(c) { company_documents_path(c) },
    purpose: "Publish company documents, decide which employees can read them, and archive old ones.",
    links: {
      "Folders" => ->(c) { company_folders_path(c) },
      "Storage Statistics" => ->(c) { company_storage_statistics_path(c) }
    }
  },
  "employee_groups" => {
    path: ->(c) { company_employee_groups_path(c) },
    purpose: "Build teams, choose each team's manager, and manage who belongs.",
    links: {
      "Employees" => ->(c) { company_employees_path(c) },
      "Departments" => ->(c) { company_departments_path(c) }
    }
  },
  "employee_profiles" => {
    path: ->(c) { company_employee_profiles_path(c) },
    purpose: "Keep detailed employee information in buckets that do not bloat the employee record.",
    links: {
      "Employees" => ->(c) { company_employees_path(c) },
      "Employee Subprofiles" => ->(c) { company_employee_subprofiles_path(c) }
    }
  },
  "employees" => {
    path: ->(c) { company_employees_path(c) },
    purpose: "Manage the people who sign in to this company, their role, and their access.",
    links: {
      "Roles" => ->(c) { company_roles_path(c) },
      "Departments" => ->(c) { company_departments_path(c) }
    }
  },
  "employee_subprofiles" => {
    path: ->(c) { company_employee_subprofiles_path(c) },
    purpose: "Add a second layer of employee detail for a specific domain or role.",
    links: {
      "Employee Profiles" => ->(c) { company_employee_profiles_path(c) },
      "Employees" => ->(c) { company_employees_path(c) }
    }
  },
  "event_configs" => {
    path: ->(c) { company_event_configs_path(c) },
    purpose: "Set the rules each event category uses for time, stock, and workflow.",
    links: {
      "Event Config Logs" => ->(c) { company_event_config_logs_path(c) },
      "Events" => ->(c) { company_events_path(c) }
    }
  },
  "events" => {
    path: ->(c) { company_events_path(c) },
    purpose: "Create dated events such as visits, bookings, stays, and parcel pickups.",
    links: {
      "Calendar" => ->(c) { company_calendar_path(c) },
      "Facilities" => ->(c) { company_facilities_path(c) }
    }
  },
  "facilities" => {
    path: ->(c) { company_facilities_path(c) },
    purpose: "Maintain the bookable spaces — rooms, tables, seats — your operations use.",
    links: {
      "Events" => ->(c) { company_events_path(c) },
      "Branches" => ->(c) { company_branches_path(c) }
    }
  },
  "invoices" => {
    path: ->(c) { company_invoices_path(c) },
    purpose: "See the money document behind each sale, its tax, and its payment state.",
    links: {
      "Orders" => ->(c) { company_orders_path(c) },
      "Tax Data" => ->(c) { company_tax_path(c) }
    }
  },
  "orders" => {
    path: ->(c) { company_orders_path(c) },
    purpose: "Track every sale from draft to paid, including its lines and totals.",
    links: {
      "Invoices" => ->(c) { company_invoices_path(c) },
      "Stocks" => ->(c) { company_stocks_path(c) }
    }
  },
  "products" => {
    path: ->(c) { company_products_path(c) },
    purpose: "Manage the physical goods you sell, priced and stocked per warehouse.",
    links: {
      "Stocks" => ->(c) { company_stocks_path(c) },
      "Categories" => ->(c) { company_categories_path(c) }
    }
  },
  "purchases" => {
    path: ->(c) { company_purchases_path(c) },
    purpose: "Buy stock from suppliers and move each purchase through its workflow.",
    links: {
      "Suppliers" => ->(c) { company_suppliers_path(c) },
      "Stock Imports" => ->(c) { company_stock_imports_path(c) }
    }
  },
  "refunds" => {
    path: ->(c) { company_refunds_path(c) },
    purpose: "Return money to customers and record why the sale was reversed.",
    links: {
      "Orders" => ->(c) { company_orders_path(c) },
      "Invoices" => ->(c) { company_invoices_path(c) }
    }
  },
  "services" => {
    path: ->(c) { company_services_path(c) },
    purpose: "Manage the non-stock work you sell, such as labour or consultations.",
    links: {
      "Products" => ->(c) { company_products_path(c) },
      "Categories" => ->(c) { company_categories_path(c) }
    }
  },
  "stock_adjustments" => {
    path: ->(c) { company_stock_adjustments_path(c) },
    purpose: "Correct on-hand stock and record the reason for every change.",
    links: {
      "Stocks" => ->(c) { company_stocks_path(c) },
      "Stock Pendings" => ->(c) { company_stock_pendings_path(c) }
    }
  },
  "stock_exports" => {
    path: ->(c) { company_stock_exports_path(c) },
    purpose: "Take stock out of a warehouse and record where it went.",
    links: {
      "Stocks" => ->(c) { company_stocks_path(c) },
      "Stock Imports" => ->(c) { company_stock_imports_path(c) }
    }
  },
  "stock_imports" => {
    path: ->(c) { company_stock_imports_path(c) },
    purpose: "Bring stock into a warehouse and record where the units came from.",
    links: {
      "Stocks" => ->(c) { company_stocks_path(c) },
      "Suppliers" => ->(c) { company_suppliers_path(c) }
    }
  },
  "stocks" => {
    path: ->(c) { company_stocks_path(c) },
    purpose: "See how many units of each product sit in each warehouse.",
    links: {
      "Stock Imports" => ->(c) { company_stock_imports_path(c) },
      "Stock Exports" => ->(c) { company_stock_exports_path(c) }
    }
  },
  "stock_transfers" => {
    path: ->(c) { company_stock_transfers_path(c) },
    purpose: "Move stock between warehouses with an explicit send and receive step.",
    links: {
      "Warehouses" => ->(c) { company_warehouses_path(c) },
      "Stocks" => ->(c) { company_stocks_path(c) }
    }
  },
  "suppliers" => {
    path: ->(c) { company_suppliers_path(c) },
    purpose: "Keep the vendors you buy stock from and what they supply.",
    links: {
      "Purchases" => ->(c) { company_purchases_path(c) },
      "Stock Imports" => ->(c) { company_stock_imports_path(c) }
    }
  },
  "tickets" => {
    path: ->(c) { company_tickets_path(c) },
    purpose: "Track internal issues — requests, repairs, tasks — through a category workflow.",
    links: {
      "Workflows" => ->(c) { company_workflows_path(c) },
      "Categories" => ->(c) { company_categories_path(c) }
    }
  },
  "warehouses" => {
    path: ->(c) { company_warehouses_path(c) },
    purpose: "Define the places that hold stock, separate from selling branches.",
    links: {
      "Stocks" => ->(c) { company_stocks_path(c) },
      "Branches" => ->(c) { company_branches_path(c) }
    }
  },
  "dashboards" => {
    path: ->(c) { company_dashboards_path(c) },
    purpose: "See what needs attention across your company right now.",
    links: {
      "Analytics" => ->(c) { company_analytics_path(c) },
      "Dashboard Config" => ->(c) { company_dashboard_path(c) }
    }
  },
  "analytics" => {
    path: ->(c) { company_analytics_path(c) },
    purpose: "Read period-based financial, customer, inventory, and workforce signals.",
    links: {
      "Dashboard" => ->(c) { company_dashboards_path(c) },
      "Analytics Config" => ->(c) { company_analytic_path(c) }
    }
  },
  "roles" => {
    path: ->(c) { company_roles_path(c) },
    purpose: "Name the job roles your company uses and control what each one can do.",
    links: {
      "Permissions" => ->(c) { company_permissions_path(c) },
      "Policies" => ->(c) { company_policies_path(c) }
    }
  },
  "permissions" => {
    path: ->(c) { company_permissions_path(c) },
    purpose: "Turn each role's access on or off by toggling the policies it holds.",
    links: {
      "Roles" => ->(c) { company_roles_path(c) },
      "Policies" => ->(c) { company_policies_path(c) }
    }
  },
  "policies" => {
    path: ->(c) { company_policies_path(c) },
    purpose: "See the individual allow and deny rules that roles are built from.",
    links: {
      "Roles" => ->(c) { company_roles_path(c) },
      "Permissions" => ->(c) { company_permissions_path(c) }
    }
  },
  "categories" => {
    path: ->(c) { company_categories_path(c) },
    purpose: "Define the categories that classify products, services, people, and more.",
    links: {
      "Dynamic Properties" => ->(c) { company_property_mappings_path(c) },
      "Dynamic Tables" => ->(c) { company_table_configs_path(c) }
    }
  },
  "property_mappings" => {
    path: ->(c) { company_property_mappings_path(c) },
    purpose: "Add the extra fields each category needs without creating database columns.",
    links: {
      "Categories" => ->(c) { company_categories_path(c) },
      "Dynamic Tables" => ->(c) { company_table_configs_path(c) }
    }
  },
  "table_configs" => {
    path: ->(c) { company_table_configs_path(c) },
    purpose: "Choose which columns each category shows, in what order, and with which filters.",
    links: {
      "Categories" => ->(c) { company_categories_path(c) },
      "Dynamic Properties" => ->(c) { company_property_mappings_path(c) }
    }
  },
  "company_settings" => {
    path: ->(c) { company_company_settings_path(c) },
    purpose: "Build the Quick Links groups that appear in everyone's sidebar.",
    links: {
      "Dashboard" => ->(c) { company_dashboards_path(c) },
      "Employees" => ->(c) { company_employees_path(c) }
    }
  },
  "discount_groups" => {
    path: ->(c) { company_discount_groups_path(c) },
    purpose: "Create discount campaigns and generate the single-use codes customers redeem.",
    links: {
      "Invoices" => ->(c) { company_invoices_path(c) },
      "Orders" => ->(c) { company_orders_path(c) }
    }
  },
  "imports" => {
    path: ->(c) { company_imports_path(c) },
    purpose: "Load owner-prepared CSV data into allowlisted tables with a dry run and rollback.",
    links: {
      "Employees" => ->(c) { company_employees_path(c) },
      "Products" => ->(c) { company_products_path(c) }
    }
  },
  "notifications" => {
    path: ->(c) { company_notifications_path(c) },
    purpose: "Read the in-app messages sent to you and mark them as read.",
    links: {
      "Notification Tags" => ->(c) { company_notification_tags_path(c) },
      "Help Center" => ->(c) { company_company_tickets_path(c) }
    }
  },
  "operation_configs" => {
    path: ->(c) { company_operation_configs_path(c) },
    purpose: "Set the company-wide defaults that every operation console inherits.",
    links: {
      "Operations" => ->(c) { company_operations_path(c) },
      "Branches" => ->(c) { company_branches_path(c) }
    }
  },
  "operations" => {
    path: ->(c) { company_operations_path(c) },
    purpose: "Launch the working consoles at your branches and warehouses.",
    links: {
      "Operation Configs" => ->(c) { company_operation_configs_path(c) },
      "Branches" => ->(c) { company_branches_path(c) }
    }
  },
  "payment_method_appointments" => {
    path: ->(c) { company_payment_method_appointments_path(c) },
    purpose: "Choose which payment methods are available at company and branch level.",
    links: {
      "Branches" => ->(c) { company_branches_path(c) },
      "Invoices" => ->(c) { company_invoices_path(c) }
    }
  },
  "workflows" => {
    path: ->(c) { company_workflows_path(c) },
    purpose: "Define the step-by-step processes purchases, refunds, tickets, and leave follow.",
    links: {
      "Purchases" => ->(c) { company_purchases_path(c) },
      "Refunds" => ->(c) { company_refunds_path(c) }
    }
  },
  "folders" => {
    path: ->(c) { company_folders_path(c) },
    purpose: "Browse the storage roots and the files inside them.",
    links: {
      "Documents" => ->(c) { company_documents_path(c) },
      "Storage Statistics" => ->(c) { company_storage_statistics_path(c) }
    }
  },
  "notification_tags" => {
    path: ->(c) { company_notification_tags_path(c) },
    purpose: "Manage the tags that decide who receives a notification.",
    links: {
      "Notifications" => ->(c) { company_notifications_path(c) },
      "Employees" => ->(c) { company_employees_path(c) }
    }
  },
  "permission_logs" => {
    path: ->(c) { company_permission_logs_path(c) },
    purpose: "Audit every change made to role and policy assignments.",
    links: {
      "Permissions" => ->(c) { company_permissions_path(c) },
      "Roles" => ->(c) { company_roles_path(c) }
    }
  },
  "stock_pendings" => {
    path: ->(c) { company_stock_pendings_path(c) },
    purpose: "See the units reserved by unpaid orders, holds, and transfers.",
    links: {
      "Stocks" => ->(c) { company_stocks_path(c) },
      "Orders" => ->(c) { company_orders_path(c) }
    }
  },
  "storage_statistics" => {
    path: ->(c) { company_storage_statistics_path(c) },
    purpose: "See how much storage the company uses and which file types fill it.",
    links: {
      "Folders" => ->(c) { company_folders_path(c) },
      "Documents" => ->(c) { company_documents_path(c) }
    }
  },
  "table_config_logs" => {
    path: ->(c) { company_table_config_logs_path(c) },
    purpose: "See who changed a table configuration and what changed.",
    links: {
      "Dynamic Tables" => ->(c) { company_table_configs_path(c) },
      "Dynamic Properties" => ->(c) { company_property_mappings_path(c) }
    }
  },
  "tax_codes" => {
    path: ->(c) { company_tax_codes_path(c) },
    purpose: "Define the tax rates products and services use at checkout.",
    links: {
      "Tax Data" => ->(c) { company_tax_path(c) },
      "Tax Config" => ->(c) { company_tax_config_path(c) }
    }
  },
  "taxes" => {
    path: ->(c) { company_tax_path(c) },
    purpose: "Report the tax collected and paid in a date range, by code.",
    links: {
      "Tax Codes" => ->(c) { company_tax_codes_path(c) },
      "Invoices" => ->(c) { company_invoices_path(c) }
    }
  },
  "attendance_configs" => {
    path: ->(c) { company_attendance_configs_path(c) },
    purpose: "Set each branch's geofence and how its check-in logs are resolved.",
    links: {
      "Attendance Config Logs" => ->(c) { company_attendance_config_logs_path(c) },
      "Branches" => ->(c) { company_branches_path(c) }
    }
  },
  "attendance_days" => {
    path: ->(c) { company_attendance_days_path(c) },
    purpose: "See the resolved daily attendance for each employee.",
    links: {
      "Attendance Logs" => ->(c) { company_attendance_logs_path(c) },
      "Attendance Months" => ->(c) { company_attendance_months_path(c) }
    }
  },
  "attendance_requests" => {
    path: ->(c) { company_attendance_requests_path(c) },
    purpose: "Review manual attendance requests and approve the valid ones.",
    links: {
      "Attendance Days" => ->(c) { company_attendance_days_path(c) },
      "Employees" => ->(c) { company_employees_path(c) }
    }
  },
  "kpi_configs" => {
    path: ->(c) { company_kpi_configs_path(c) },
    purpose: "Define the rules the company uses to score employee performance.",
    links: {
      "Performance" => ->(c) { company_performance_index_path(c) },
      "Employees" => ->(c) { company_employees_path(c) }
    }
  },
  "payrolls" => {
    path: ->(c) { company_payroll_path(c) },
    purpose: "Generate and review monthly pay from each employee's attendance month.",
    links: {
      "Attendance Months" => ->(c) { company_attendance_months_path(c) },
      "Payroll Config" => ->(c) { company_payroll_config_path(c) }
    }
  },
  "performance" => {
    path: ->(c) { company_performance_index_path(c) },
    purpose: "Compare employee KPI scores for the selected period and scope.",
    links: {
      "KPI Settings" => ->(c) { company_kpi_configs_path(c) },
      "Employees" => ->(c) { company_employees_path(c) }
    }
  },
  "scheduled_shifts" => {
    path: ->(c) { company_scheduled_shifts_path(c) },
    purpose: "Roster which employee works which shift on each date.",
    links: {
      "Shift Templates" => ->(c) { company_shift_templates_path(c) },
      "Attendance Logs" => ->(c) { company_attendance_logs_path(c) }
    }
  },
  "shift_templates" => {
    path: ->(c) { company_shift_templates_path(c) },
    purpose: "Define reusable shifts with start, end, grace, and unpaid break.",
    links: {
      "Shifts" => ->(c) { company_scheduled_shifts_path(c) },
      "Attendance Days" => ->(c) { company_attendance_days_path(c) }
    }
  },
  "attendance_config_logs" => {
    path: ->(c) { company_attendance_config_logs_path(c) },
    purpose: "Audit changes to branch attendance settings.",
    links: {
      "Attendance Configs" => ->(c) { company_attendance_configs_path(c) },
      "Branches" => ->(c) { company_branches_path(c) }
    }
  },
  "attendance_logs" => {
    path: ->(c) { company_attendance_logs_path(c) },
    purpose: "Inspect the raw, immutable check-in and check-out events.",
    links: {
      "Attendance Days" => ->(c) { company_attendance_days_path(c) },
      "Attendance Configs" => ->(c) { company_attendance_configs_path(c) }
    }
  },
  "attendance_months" => {
    path: ->(c) { company_attendance_months_path(c) },
    purpose: "See each employee's monthly attendance rollup, ready for payroll.",
    links: {
      "Payroll Data" => ->(c) { company_payroll_path(c) },
      "Attendance Days" => ->(c) { company_attendance_days_path(c) }
    }
  },
  "calendars" => {
    path: ->(c) { company_calendar_path(c) },
    purpose: "See events on a month, week, or day board and open them in place.",
    links: {
      "Events" => ->(c) { company_events_path(c) },
      "Facilities" => ->(c) { company_facilities_path(c) }
    }
  },
  "event_config_logs" => {
    path: ->(c) { company_event_config_logs_path(c) },
    purpose: "Audit changes to event category settings.",
    links: {
      "Event Configs" => ->(c) { company_event_configs_path(c) },
      "Events" => ->(c) { company_events_path(c) }
    }
  },
  "exams" => {
    path: ->(c) { company_exams_path(c) },
    purpose: "Build timed assessments from the question bank and assign them to employees.",
    links: {
      "Question Bank" => ->(c) { company_questions_path(c) },
      "My Exams" => ->(c) { company_my_exams_path(c) }
    }
  },
  "my_exams" => {
    path: ->(c) { company_my_exams_path(c) },
    purpose: "Take the exams assigned to you and see your past results.",
    links: {
      "Notifications" => ->(c) { company_notifications_path(c) },
      "My Profile" => ->(c) { company_employee_path(c, c.employees.find_by(business_type: "owner").id) }
    }
  },
  "questions" => {
    path: ->(c) { company_questions_path(c) },
    purpose: "Maintain the reusable question bank that exams are built from.",
    links: {
      "Exams" => ->(c) { company_exams_path(c) },
      "Categories" => ->(c) { company_categories_path(c) }
    }
  }
  # Wave rows are appended here.
}.freeze

# Pages that render their title through Companies_LayoutController#renderTableTitle.
# They need a category (and a table config for non-importable resources) for the
# title — and therefore the icon — to render.
PAGE_HELP_TABLE_KEYS = %w[
  branches brands customer_profiles customers customer_subprofiles departments documents
  employee_groups employee_profiles employees employee_subprofiles events
  facilities invoices orders products purchases refunds services stock_adjustments
  stock_exports stock_imports stocks stock_transfers suppliers tickets warehouses
].freeze

RSpec.feature "Page Help panels", type: :feature, js: true do
  let(:company) { create(:company) }
  let(:owner) { company.user }

  before do |example|
    sign_in(owner)

    page_key = example.metadata[:page_key]
    if PAGE_HELP_TABLE_KEYS.include?(page_key)
      category = Seed::CategoryService.find_or_create_for(company: company, resource_name: page_key)
      Seed::TableConfigService.create(company: company, resource_name: page_key, category: category)
    end

    page.execute_script("localStorage.clear()")

    company_data = JSON.parse(company.to_json).merge(
      "property_mappings" => company.property_mappings.reset.map { |pm| JSON.parse(pm.to_json) },
      "table_configs" => company.table_configs.reset.map { |tc| JSON.parse(tc.to_json) },
      "categories" => company.categories.reset.map { |c| JSON.parse(c.to_json) },
      "branches" => company.branches.reset.map { |b| JSON.parse(b.to_json) },
      "departments" => company.departments.reset.map { |d| JSON.parse(d.to_json) },
      "roles" => company.roles.reset.map { |r| JSON.parse(r.to_json) }
    )

    page.execute_script("localStorage.setItem('client_cache_data', arguments[0])",
      {
        user: JSON.parse(owner.to_json),
        companies: [ company_data ],
        enums: {},
        employees: company.employees.reset.map { |e| JSON.parse(e.to_json) }
      }.to_json)
    page.execute_script("localStorage.setItem('client_cache_version', 'forced')")
    page.execute_script("document.cookie = 'client_cache_version=forced; path=/'")
  end

  scenario "Help Center explains itself in Vietnamese" do
    page.execute_script("localStorage.setItem('languageCode', 'vi')")
    page.execute_script("document.cookie = 'language_code=vi; path=/'")

    visit company_company_tickets_path(company)
    find("button[data-page-help='company_tickets']", wait: 15).click

    within("[data-popover-panel]", wait: 5) do
      expect(page).to have_content("Gửi yêu cầu hỗ trợ tới Skyceer và theo dõi mọi yêu cầu cho đến khi được giải quyết.")
      expect(page).to have_content("Phiếu mới mặc định là Chỉ mình tôi; chuyển sang Mọi người để chia sẻ.")
      expect(page).to have_link("Tạo Phiếu Mới")
      expect(page).to have_content(/cách hoạt động/i)
    end
  end

  PAGE_HELP_PAGES.each do |key, row|
    scenario "#{key} exposes page help", page_key: key do
      visit instance_exec(company, &row[:path])

      trigger = find("button[data-page-help='#{key}']", wait: 15)
      trigger.click

      panel = find("[data-popover-panel]", wait: 5)
      within(panel) do
        expect(page).to have_content(row[:purpose])
        expect(page).to have_content(/how it works/i)
        expect(all("li").size).to be_between(1, 3)
        expect(all("a").size).to be_between(2, 4)

        row[:links].each do |label, path|
          expect(page).to have_link(label, href: instance_exec(company, &path))
        end
      end
    end
  end
end
