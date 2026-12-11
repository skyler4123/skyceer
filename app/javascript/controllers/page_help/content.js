// Page Help registry — one entry per company page, keyed by the same key the
// sidebar uses (e.g. "company_tickets"). English only: every string here is a
// translate() key; Vietnamese lives in helpers/dictionary.js (docs/LANGUAGE.md).
// The panel is a signpost, not an article: purpose <= 20 words, <= 3 "how"
// bullets (<= 12 words each), 2-3 links. Longer explanations belong in the FAQ.
// Docs: docs/PAGE_HELP.md
export const PAGE_HELP = {
  company_tickets: {
    purpose: "Ask Skyceer support for help and track every request until it is resolved.",
    how: [
      "New tickets start as Only me; switch to Everyone to share them.",
      "Support replies and status changes appear on the ticket.",
      "Use Mine only to hide tickets raised by other employees."
    ],
    links: [
      {
        label: "New Ticket",
        icon: "add",
        path: (companyId) => Helpers.new_company_company_ticket_path(companyId)
      },
      {
        label: "Browse FAQ",
        icon: "menu_book",
        path: (companyId) => Helpers.company_faq_path(companyId)
      },
      {
        label: "Notifications",
        icon: "notifications",
        path: (companyId) => Helpers.company_notifications_path(companyId)
      }
    ]
  },
  branches: {
    purpose: "Create the selling and service locations your company operates from.",
    how: [
      "Each branch can have its own payment methods, attendance settings, and operations.",
      "Employees and orders belong to a branch; stock belongs to a warehouse.",
      "Appoint an operation at a branch before staff can launch it."
    ],
    links: [
      { label: "Departments", icon: "family_group", path: (cid) => Helpers.company_departments_path(cid) },
      { label: "Warehouses", icon: "warehouse", path: (cid) => Helpers.company_warehouses_path(cid) },
      { label: "Payment Methods", icon: "payments", path: (cid) => Helpers.company_payment_method_appointments_path(cid) }
    ]
  },
  brands: {
    purpose: "Group the products you sell under brands and filter the catalog by brand.",
    how: [
      "Assign a brand on the product form; filter the catalog by brand.",
      "Brands use their own category, custom fields, and table columns."
    ],
    links: [
      { label: "Products", icon: "inventory_2", path: (cid) => Helpers.company_products_path(cid) },
      { label: "Categories", icon: "category", path: (cid) => Helpers.company_categories_path(cid) }
    ]
  },
  customer_profiles: {
    purpose: "Keep detailed customer information in buckets that do not bloat the customer record.",
    how: [
      "A profile belongs to one customer and one category.",
      "Its category decides fields; label sensitive fields in Dynamic Properties.",
      "Subprofiles hang under a profile for a second level of detail."
    ],
    links: [
      { label: "Customers", icon: "person_add", path: (cid) => Helpers.company_customers_path(cid) },
      { label: "Customer Subprofiles", icon: "cards", path: (cid) => Helpers.company_customer_subprofiles_path(cid) },
      { label: "Categories", icon: "category", path: (cid) => Helpers.company_categories_path(cid) }
    ]
  },
  customers: {
    purpose: "Store the people and organisations you sell to, with contacts and history.",
    how: [
      "The customer category decides which extra fields the form asks for.",
      "Orders, invoices, and events link back to the customer.",
      "Sensitive category fields stay hidden and masked except owner/self."
    ],
    links: [
      { label: "Orders", icon: "order_approve", path: (cid) => Helpers.company_orders_path(cid) },
      { label: "Invoices", icon: "receipt_long", path: (cid) => Helpers.company_invoices_path(cid) },
      { label: "Customer Profiles", icon: "badge", path: (cid) => Helpers.company_customer_profiles_path(cid) }
    ]
  },
  customer_subprofiles: {
    purpose: "Add a second layer of customer detail for a specific domain or service.",
    how: [
      "Each subprofile hangs under one customer profile.",
      "Its category decides fields; label sensitive fields in Dynamic Properties."
    ],
    links: [
      { label: "Customer Profiles", icon: "badge", path: (cid) => Helpers.company_customer_profiles_path(cid) },
      { label: "Customers", icon: "person_add", path: (cid) => Helpers.company_customers_path(cid) },
      { label: "Categories", icon: "category", path: (cid) => Helpers.company_categories_path(cid) }
    ]
  },
  departments: {
    purpose: "Group employees into the departments your company is organised by.",
    how: [
      "An employee can belong to several departments through appointments.",
      "A department is not a team; reporting managers live on Employee Groups.",
      "Departments appear on employee records and KPI scopes."
    ],
    links: [
      { label: "Employees", icon: "groups", path: (cid) => Helpers.company_employees_path(cid) },
      { label: "Employee Groups", icon: "group_work", path: (cid) => Helpers.company_employee_groups_path(cid) },
      { label: "Branches", icon: "apartment", path: (cid) => Helpers.company_branches_path(cid) }
    ]
  },
  documents: {
    purpose: "Publish company documents, decide which employees can read them, and archive old ones.",
    how: [
      "New documents start as draft; publishing makes them visible.",
      "Access is granted per employee through appointments.",
      "Archiving keeps the document and its history but hides it."
    ],
    links: [
      { label: "Folders", icon: "folder", path: (cid) => Helpers.company_folders_path(cid) },
      { label: "Storage Statistics", icon: "pie_chart", path: (cid) => Helpers.company_storage_statistics_path(cid) },
      { label: "Employees", icon: "groups", path: (cid) => Helpers.company_employees_path(cid) }
    ]
  },
  employee_groups: {
    purpose: "Build teams, choose each team's manager, and manage who belongs.",
    how: [
      "The selected manager is always enrolled as a team member.",
      "An employee can belong to several teams and report to several managers.",
      "Teams organise reporting; they do not grant permissions."
    ],
    links: [
      { label: "Employees", icon: "groups", path: (cid) => Helpers.company_employees_path(cid) },
      { label: "Departments", icon: "family_group", path: (cid) => Helpers.company_departments_path(cid) },
      { label: "Roles", icon: "badge", path: (cid) => Helpers.company_roles_path(cid) }
    ]
  },
  employee_profiles: {
    purpose: "Keep detailed employee information in buckets that do not bloat the employee record.",
    how: [
      "A profile belongs to one employee and one category.",
      "Its category decides fields; label sensitive fields in Dynamic Properties.",
      "Subprofiles hang under a profile for a second level of detail."
    ],
    links: [
      { label: "Employees", icon: "groups", path: (cid) => Helpers.company_employees_path(cid) },
      { label: "Employee Subprofiles", icon: "cards", path: (cid) => Helpers.company_employee_subprofiles_path(cid) },
      { label: "Categories", icon: "category", path: (cid) => Helpers.company_categories_path(cid) }
    ]
  },
  employees: {
    purpose: "Manage the people who sign in to this company, their role, and their access.",
    how: [
      "A role sets what an employee can do; policies refine it.",
      "The employee category adds the extra fields you defined.",
      "Sensitive category fields stay hidden and masked except owner/self."
    ],
    links: [
      { label: "Roles", icon: "badge", path: (cid) => Helpers.company_roles_path(cid) },
      { label: "Departments", icon: "family_group", path: (cid) => Helpers.company_departments_path(cid) },
      { label: "Branches", icon: "apartment", path: (cid) => Helpers.company_branches_path(cid) }
    ]
  },
  employee_subprofiles: {
    purpose: "Add a second layer of employee detail for a specific domain or role.",
    how: [
      "Each subprofile hangs under one employee profile.",
      "Its category decides fields; label sensitive fields in Dynamic Properties."
    ],
    links: [
      { label: "Employee Profiles", icon: "badge", path: (cid) => Helpers.company_employee_profiles_path(cid) },
      { label: "Employees", icon: "groups", path: (cid) => Helpers.company_employees_path(cid) },
      { label: "Categories", icon: "category", path: (cid) => Helpers.company_categories_path(cid) }
    ]
  },
  event_configs: {
    purpose: "Set the rules each event category uses for time, stock, and workflow.",
    how: [
      "A config applies on save; events saved earlier keep their values.",
      "It can reserve stock and warn when availability is exceeded.",
      "Every save writes an entry to Event Config Logs."
    ],
    links: [
      { label: "Event Config Logs", icon: "history", path: (cid) => Helpers.company_event_config_logs_path(cid) },
      { label: "Events", icon: "event", path: (cid) => Helpers.company_events_path(cid) },
      { label: "Categories", icon: "category", path: (cid) => Helpers.company_categories_path(cid) }
    ]
  },
  events: {
    purpose: "Create dated events such as visits, bookings, stays, and parcel pickups.",
    how: [
      "Events link to customers, employees, services, facilities, and products.",
      "An open event holds stock; finishing it releases the stock.",
      "Completing an event can create the order and its invoice."
    ],
    links: [
      { label: "Calendar", icon: "calendar_month", path: (cid) => Helpers.company_calendar_path(cid) },
      { label: "Facilities", icon: "meeting_room", path: (cid) => Helpers.company_facilities_path(cid) },
      { label: "Event Configs", icon: "tune", path: (cid) => Helpers.company_event_configs_path(cid) }
    ]
  },
  facilities: {
    purpose: "Maintain the bookable spaces — rooms, tables, seats — your operations use.",
    how: [
      "Facilities belong to a branch and appear in the Booking console.",
      "Capacity and category decide how a space can be reserved."
    ],
    links: [
      { label: "Events", icon: "event", path: (cid) => Helpers.company_events_path(cid) },
      { label: "Branches", icon: "apartment", path: (cid) => Helpers.company_branches_path(cid) },
      { label: "Operations", icon: "description", path: (cid) => Helpers.company_operations_path(cid) }
    ]
  },
  invoices: {
    purpose: "See the money document behind each sale, its tax, and its payment state.",
    how: [
      "Applying a discount code reduces the invoice price at creation.",
      "Paying the invoice consumes the discount and clears stock holds.",
      "Tax totals here feed the Tax Data report."
    ],
    links: [
      { label: "Orders", icon: "order_approve", path: (cid) => Helpers.company_orders_path(cid) },
      { label: "Tax Data", icon: "calculate", path: (cid) => Helpers.company_tax_path(cid) },
      { label: "Refunds", icon: "undo", path: (cid) => Helpers.company_refunds_path(cid) }
    ]
  },
  orders: {
    purpose: "Track every sale from draft to paid, including its lines and totals.",
    how: [
      "An unpaid order reserves stock as pending, not as a deduction.",
      "The employee on the order receives the KPI credit.",
      "Payment creates the invoice that carries tax and discounts."
    ],
    links: [
      { label: "Invoices", icon: "receipt_long", path: (cid) => Helpers.company_invoices_path(cid) },
      { label: "Stocks", icon: "inventory", path: (cid) => Helpers.company_stocks_path(cid) },
      { label: "Performance", icon: "leaderboard", path: (cid) => Helpers.company_performance_index_path(cid) }
    ]
  },
  products: {
    purpose: "Manage the physical goods you sell, priced and stocked per warehouse.",
    how: [
      "The product category decides which extra fields and columns appear.",
      "Quantity is computed from stock rows; edit stock to change it.",
      "A product can only be sold from a warehouse that stocks it."
    ],
    links: [
      { label: "Stocks", icon: "inventory", path: (cid) => Helpers.company_stocks_path(cid) },
      { label: "Categories", icon: "category", path: (cid) => Helpers.company_categories_path(cid) },
      { label: "Warehouses", icon: "warehouse", path: (cid) => Helpers.company_warehouses_path(cid) }
    ]
  },
  purchases: {
    purpose: "Buy stock from suppliers and move each purchase through its workflow.",
    how: [
      "Each purchase follows the workflow defined for its category.",
      "Completing the approved step adds its lines to stock.",
      "Only permitted roles can advance a step; every step is logged."
    ],
    links: [
      { label: "Suppliers", icon: "local_shipping", path: (cid) => Helpers.company_suppliers_path(cid) },
      { label: "Stock Imports", icon: "download", path: (cid) => Helpers.company_stock_imports_path(cid) },
      { label: "Workflows", icon: "account_tree", path: (cid) => Helpers.company_workflows_path(cid) }
    ]
  },
  refunds: {
    purpose: "Return money to customers and record why the sale was reversed.",
    how: [
      "A refund follows the workflow assigned to its category.",
      "Advancing a refund records the decision; it does not move stock."
    ],
    links: [
      { label: "Orders", icon: "order_approve", path: (cid) => Helpers.company_orders_path(cid) },
      { label: "Invoices", icon: "receipt_long", path: (cid) => Helpers.company_invoices_path(cid) },
      { label: "Workflows", icon: "account_tree", path: (cid) => Helpers.company_workflows_path(cid) }
    ]
  },
  services: {
    purpose: "Manage the non-stock work you sell, such as labour or consultations.",
    how: [
      "Services use categories for their extra fields, like products do.",
      "A service on an order adds its price without changing stock."
    ],
    links: [
      { label: "Products", icon: "inventory_2", path: (cid) => Helpers.company_products_path(cid) },
      { label: "Categories", icon: "category", path: (cid) => Helpers.company_categories_path(cid) },
      { label: "Orders", icon: "order_approve", path: (cid) => Helpers.company_orders_path(cid) }
    ]
  },
  stock_adjustments: {
    purpose: "Correct on-hand stock and record the reason for every change.",
    how: [
      "An adjustment writes a stock transaction and changes quantity at once.",
      "Use it for damage, counts, or corrections, never to sell stock."
    ],
    links: [
      { label: "Stocks", icon: "inventory", path: (cid) => Helpers.company_stocks_path(cid) },
      { label: "Stock Pendings", icon: "schedule", path: (cid) => Helpers.company_stock_pendings_path(cid) },
      { label: "Warehouses", icon: "warehouse", path: (cid) => Helpers.company_warehouses_path(cid) }
    ]
  },
  stock_exports: {
    purpose: "Take stock out of a warehouse and record where it went.",
    how: [
      "Exporting reduces on-hand quantity in the source warehouse.",
      "Each export keeps its lines, status, and transaction history."
    ],
    links: [
      { label: "Stocks", icon: "inventory", path: (cid) => Helpers.company_stocks_path(cid) },
      { label: "Stock Imports", icon: "download", path: (cid) => Helpers.company_stock_imports_path(cid) },
      { label: "Warehouses", icon: "warehouse", path: (cid) => Helpers.company_warehouses_path(cid) }
    ]
  },
  stock_imports: {
    purpose: "Bring stock into a warehouse and record where the units came from.",
    how: [
      "Importing increases on-hand quantity in the target warehouse.",
      "Each import keeps its lines, supplier reference, and status."
    ],
    links: [
      { label: "Stocks", icon: "inventory", path: (cid) => Helpers.company_stocks_path(cid) },
      { label: "Suppliers", icon: "local_shipping", path: (cid) => Helpers.company_suppliers_path(cid) },
      { label: "Warehouses", icon: "warehouse", path: (cid) => Helpers.company_warehouses_path(cid) }
    ]
  },
  stocks: {
    purpose: "See how many units of each product sit in each warehouse.",
    how: [
      "This page is the source of truth for on-hand quantity.",
      "Pending units are promised but not deducted yet.",
      "Every movement writes a transaction you can trace."
    ],
    links: [
      { label: "Stock Imports", icon: "download", path: (cid) => Helpers.company_stock_imports_path(cid) },
      { label: "Stock Exports", icon: "upload", path: (cid) => Helpers.company_stock_exports_path(cid) },
      { label: "Stock Pendings", icon: "schedule", path: (cid) => Helpers.company_stock_pendings_path(cid) }
    ]
  },
  stock_transfers: {
    purpose: "Move stock between warehouses with an explicit send and receive step.",
    how: [
      "Initiating a transfer holds the units in the source warehouse.",
      "Only receiving the transfer adds the units to the destination.",
      "Cancelling before receipt releases the hold."
    ],
    links: [
      { label: "Warehouses", icon: "warehouse", path: (cid) => Helpers.company_warehouses_path(cid) },
      { label: "Stocks", icon: "inventory", path: (cid) => Helpers.company_stocks_path(cid) },
      { label: "Stock Adjustments", icon: "tune", path: (cid) => Helpers.company_stock_adjustments_path(cid) }
    ]
  },
  suppliers: {
    purpose: "Keep the vendors you buy stock from and what they supply.",
    how: [
      "Purchases and stock imports reference a supplier.",
      "Supplier categories add the extra fields your company needs."
    ],
    links: [
      { label: "Purchases", icon: "shopping_cart", path: (cid) => Helpers.company_purchases_path(cid) },
      { label: "Stock Imports", icon: "download", path: (cid) => Helpers.company_stock_imports_path(cid) },
      { label: "Products", icon: "inventory_2", path: (cid) => Helpers.company_products_path(cid) }
    ]
  },
  tickets: {
    purpose: "Track internal issues — requests, repairs, tasks — through a category workflow.",
    how: [
      "Each ticket follows the workflow assigned to its category.",
      "Advancing a ticket records the step, the actor, and the time.",
      "Assign a ticket to show who owns the next step."
    ],
    links: [
      { label: "Workflows", icon: "account_tree", path: (cid) => Helpers.company_workflows_path(cid) },
      { label: "Categories", icon: "category", path: (cid) => Helpers.company_categories_path(cid) },
      { label: "Employees", icon: "groups", path: (cid) => Helpers.company_employees_path(cid) }
    ]
  },
  warehouses: {
    purpose: "Define the places that hold stock, separate from selling branches.",
    how: [
      "Stock quantity always belongs to one product in one warehouse.",
      "The Inventory operation runs at a warehouse, not a branch."
    ],
    links: [
      { label: "Stocks", icon: "inventory", path: (cid) => Helpers.company_stocks_path(cid) },
      { label: "Branches", icon: "apartment", path: (cid) => Helpers.company_branches_path(cid) },
      { label: "Operations", icon: "description", path: (cid) => Helpers.company_operations_path(cid) }
    ]
  },
  dashboards: {
    purpose: "See what needs attention across your company right now.",
    how: [
      "Blocks come from Dashboard Config; only enabled blocks render.",
      "Figures come from recorded orders, stock, and attendance.",
      "The wallet block shows the balance before the next access fee."
    ],
    links: [
      { label: "Analytics", icon: "insights", path: (cid) => Helpers.company_analytics_path(cid) },
      { label: "Dashboard Config", icon: "dashboard_customize", path: (cid) => Helpers.company_dashboard_path(cid) },
      { label: "Orders", icon: "order_approve", path: (cid) => Helpers.company_orders_path(cid) }
    ]
  },
  analytics: {
    purpose: "Read period-based financial, customer, inventory, and workforce signals.",
    how: [
      "Blocks come from Analytics Config; only enabled blocks render.",
      "Every block follows the period selected at the top.",
      "Figures are computed from recorded orders, stock, and attendance."
    ],
    links: [
      { label: "Dashboard", icon: "dashboard", path: (cid) => Helpers.company_dashboards_path(cid) },
      { label: "Analytics Config", icon: "tune", path: (cid) => Helpers.company_analytic_path(cid) },
      { label: "Invoices", icon: "receipt_long", path: (cid) => Helpers.company_invoices_path(cid) }
    ]
  },
  roles: {
    purpose: "Name the job roles your company uses and control what each one can do.",
    how: [
      "Each role gets a paired notification tag such as All Managers.",
      "The owner role cannot be edited or removed.",
      "A role's access comes from the policies attached to it."
    ],
    links: [
      { label: "Permissions", icon: "shield", path: (cid) => Helpers.company_permissions_path(cid) },
      { label: "Policies", icon: "security", path: (cid) => Helpers.company_policies_path(cid) },
      { label: "Employees", icon: "groups", path: (cid) => Helpers.company_employees_path(cid) }
    ]
  },
  permissions: {
    purpose: "Turn each role's access on or off by toggling the policies it holds.",
    how: [
      "The owner bypasses every check; other roles are matched policy by policy.",
      "A change applies to that role's employees on their next request.",
      "Toggle a whole resource, or open it to choose single actions."
    ],
    links: [
      { label: "Roles", icon: "badge", path: (cid) => Helpers.company_roles_path(cid) },
      { label: "Policies", icon: "security", path: (cid) => Helpers.company_policies_path(cid) },
      { label: "Permission Logs", icon: "history", path: (cid) => Helpers.company_permission_logs_path(cid) }
    ]
  },
  policies: {
    purpose: "See the individual allow and deny rules that roles are built from.",
    how: [
      "A policy names one action on one subject, plus matching conditions.",
      "Policies are attached to roles, never directly to employees.",
      "Permission Logs records changes to policy assignments."
    ],
    links: [
      { label: "Roles", icon: "badge", path: (cid) => Helpers.company_roles_path(cid) },
      { label: "Permissions", icon: "shield", path: (cid) => Helpers.company_permissions_path(cid) },
      { label: "Permission Logs", icon: "history", path: (cid) => Helpers.company_permission_logs_path(cid) }
    ]
  },
  categories: {
    purpose: "Define the categories that classify products, services, people, and more.",
    how: [
      "Each category belongs to one resource, such as products or employees.",
      "Choosing a category decides which extra fields and columns appear.",
      "A category can carry its own property mapping, table config, and workflow."
    ],
    links: [
      { label: "Dynamic Properties", icon: "settings_applications", path: (cid) => Helpers.company_property_mappings_path(cid) },
      { label: "Dynamic Tables", icon: "table", path: (cid) => Helpers.company_table_configs_path(cid) },
      { label: "Products", icon: "inventory_2", path: (cid) => Helpers.company_products_path(cid) }
    ]
  },
  property_mappings: {
    purpose: "Add the extra fields each category needs without creating database columns.",
    how: [
      "A mapping belongs to one category and lists its custom fields.",
      "The field type decides the input, validation, and column format.",
      "Fields are not personal data by default. Label bank, health, or ID fields Sensitive so Skyceer hides, masks and excludes them from search."
    ],
    links: [
      { label: "Categories", icon: "category", path: (cid) => Helpers.company_categories_path(cid) },
      { label: "Dynamic Tables", icon: "table", path: (cid) => Helpers.company_table_configs_path(cid) },
      { label: "Imports", icon: "file_upload", path: (cid) => Helpers.company_imports_path(cid) }
    ]
  },
  table_configs: {
    purpose: "Choose which columns each category shows, in what order, and with which filters.",
    how: [
      "One table config belongs to one category and drives that list page.",
      "Sensitive columns start hidden; hiding keeps the data.",
      "Computed columns are read-only and cannot be searched."
    ],
    links: [
      { label: "Categories", icon: "category", path: (cid) => Helpers.company_categories_path(cid) },
      { label: "Dynamic Properties", icon: "settings_applications", path: (cid) => Helpers.company_property_mappings_path(cid) },
      { label: "Table Config Logs", icon: "history", path: (cid) => Helpers.company_table_config_logs_path(cid) }
    ]
  },
  company_settings: {
    purpose: "Build the Quick Links groups that appear in everyone's sidebar.",
    how: [
      "Groups and links are shared with every employee in the company.",
      "Each link needs a name and a URL pointing at a page.",
      "Changes appear in each employee's sidebar on their next load."
    ],
    links: [
      { label: "Dashboard", icon: "dashboard", path: (cid) => Helpers.company_dashboards_path(cid) },
      { label: "Employees", icon: "groups", path: (cid) => Helpers.company_employees_path(cid) },
      { label: "Help Center", icon: "help", path: (cid) => Helpers.company_company_tickets_path(cid) }
    ]
  },
  discount_groups: {
    purpose: "Create discount campaigns and generate the single-use codes customers redeem.",
    how: [
      "Codes are generated in bulk under one campaign group.",
      "Payment reserves a code; paying the invoice consumes it.",
      "The invoice price is reduced at creation, not after payment."
    ],
    links: [
      { label: "Invoices", icon: "receipt_long", path: (cid) => Helpers.company_invoices_path(cid) },
      { label: "Orders", icon: "order_approve", path: (cid) => Helpers.company_orders_path(cid) },
      { label: "Products", icon: "inventory_2", path: (cid) => Helpers.company_products_path(cid) }
    ]
  },
  imports: {
    purpose: "Load owner-prepared CSV data into allowlisted tables with a dry run and rollback.",
    how: [
      "Only the listed master-data tables can be imported.",
      "The dry run must pass; the file cannot change before approval.",
      "Rollback removes the records that the import created."
    ],
    links: [
      { label: "Employees", icon: "groups", path: (cid) => Helpers.company_employees_path(cid) },
      { label: "Products", icon: "inventory_2", path: (cid) => Helpers.company_products_path(cid) },
      { label: "Customers", icon: "person_add", path: (cid) => Helpers.company_customers_path(cid) }
    ]
  },
  notifications: {
    purpose: "Read the in-app messages sent to you and mark them as read.",
    how: [
      "Visibility is decided when the message is sent, using tags.",
      "The unread count drives the bell badge in the header.",
      "Marking all read clears the badge but keeps the history."
    ],
    links: [
      { label: "Notification Tags", icon: "sell", path: (cid) => Helpers.company_notification_tags_path(cid) },
      { label: "Help Center", icon: "help", path: (cid) => Helpers.company_company_tickets_path(cid) },
      { label: "My Exams", icon: "assignment", path: (cid) => Helpers.company_my_exams_path(cid) }
    ]
  },
  operation_configs: {
    purpose: "Set the company-wide defaults that every operation console inherits.",
    how: [
      "Saving here resets every branch and warehouse override for that operation.",
      "Location appointments inherit these values until they set their own."
    ],
    links: [
      { label: "Operations", icon: "description", path: (cid) => Helpers.company_operations_path(cid) },
      { label: "Branches", icon: "apartment", path: (cid) => Helpers.company_branches_path(cid) },
      { label: "Warehouses", icon: "warehouse", path: (cid) => Helpers.company_warehouses_path(cid) }
    ]
  },
  operations: {
    purpose: "Launch the working consoles at your branches and warehouses.",
    how: [
      "An operation is available only where it has been appointed.",
      "Company configs set defaults; a location appointment may override them.",
      "Access is checked by role before a console opens."
    ],
    links: [
      { label: "Operation Configs", icon: "tune", path: (cid) => Helpers.company_operation_configs_path(cid) },
      { label: "Branches", icon: "apartment", path: (cid) => Helpers.company_branches_path(cid) },
      { label: "Warehouses", icon: "warehouse", path: (cid) => Helpers.company_warehouses_path(cid) }
    ]
  },
  payment_method_appointments: {
    purpose: "Choose which payment methods are available at company and branch level.",
    how: [
      "Company-level methods are the pool a branch can switch on.",
      "A branch can turn a method off without changing the company setting.",
      "Changes apply to new checkouts, not orders already paid."
    ],
    links: [
      { label: "Branches", icon: "apartment", path: (cid) => Helpers.company_branches_path(cid) },
      { label: "Invoices", icon: "receipt_long", path: (cid) => Helpers.company_invoices_path(cid) },
      { label: "Orders", icon: "order_approve", path: (cid) => Helpers.company_orders_path(cid) }
    ]
  },
  workflows: {
    purpose: "Define the step-by-step processes purchases, refunds, tickets, and leave follow.",
    how: [
      "A workflow belongs to one category and serves that category's records.",
      "Moving a record forward checks the current step and permission.",
      "Every move writes the actor, outcome, and time to the record's log."
    ],
    links: [
      { label: "Purchases", icon: "shopping_cart", path: (cid) => Helpers.company_purchases_path(cid) },
      { label: "Refunds", icon: "undo", path: (cid) => Helpers.company_refunds_path(cid) },
      { label: "Tickets", icon: "confirmation_number", path: (cid) => Helpers.company_tickets_path(cid) }
    ]
  },
  folders: {
    purpose: "Browse the storage roots and the files inside them.",
    how: [
      "Roots act as buckets; files live only inside a folder.",
      "A folder can only be deleted when it is empty.",
      "Deleting a file is permanent; there is no recycle bin."
    ],
    links: [
      { label: "Documents", icon: "article", path: (cid) => Helpers.company_documents_path(cid) },
      { label: "Storage Statistics", icon: "pie_chart", path: (cid) => Helpers.company_storage_statistics_path(cid) },
      { label: "Imports", icon: "file_upload", path: (cid) => Helpers.company_imports_path(cid) }
    ]
  },
  notification_tags: {
    purpose: "Manage the tags that decide who receives a notification.",
    how: [
      "System tags such as All Employees are read-only.",
      "Custom tags can be renamed and deleted.",
      "A tag with no recipients sends nothing."
    ],
    links: [
      { label: "Notifications", icon: "notifications", path: (cid) => Helpers.company_notifications_path(cid) },
      { label: "Employees", icon: "groups", path: (cid) => Helpers.company_employees_path(cid) },
      { label: "Roles", icon: "badge", path: (cid) => Helpers.company_roles_path(cid) }
    ]
  },
  permission_logs: {
    purpose: "Audit every change made to role and policy assignments.",
    how: [
      "Each row records the actor, the change, and when it happened.",
      "Logs are read-only; use them to trace unexpected access."
    ],
    links: [
      { label: "Permissions", icon: "shield", path: (cid) => Helpers.company_permissions_path(cid) },
      { label: "Roles", icon: "badge", path: (cid) => Helpers.company_roles_path(cid) },
      { label: "Policies", icon: "security", path: (cid) => Helpers.company_policies_path(cid) }
    ]
  },
  stock_pendings: {
    purpose: "See the units reserved by unpaid orders, holds, and transfers.",
    how: [
      "Pending units are not deducted from on-hand quantity yet.",
      "Releasing a pending returns the units to availability.",
      "Cancelling the source order releases its pending rows."
    ],
    links: [
      { label: "Stocks", icon: "inventory", path: (cid) => Helpers.company_stocks_path(cid) },
      { label: "Orders", icon: "order_approve", path: (cid) => Helpers.company_orders_path(cid) },
      { label: "Stock Transfers", icon: "swap_horiz", path: (cid) => Helpers.company_stock_transfers_path(cid) }
    ]
  },
  storage_statistics: {
    purpose: "See how much storage the company uses and which file types fill it.",
    how: [
      "Totals cover every folder the company owns.",
      "Figures refresh when the page loads; they are not live."
    ],
    links: [
      { label: "Folders", icon: "folder", path: (cid) => Helpers.company_folders_path(cid) },
      { label: "Documents", icon: "article", path: (cid) => Helpers.company_documents_path(cid) },
      { label: "Imports", icon: "file_upload", path: (cid) => Helpers.company_imports_path(cid) }
    ]
  },
  table_config_logs: {
    purpose: "See who changed a table configuration and what changed.",
    how: [
      "Each save of a table config appends an entry.",
      "Logs are read-only and keep an immutable snapshot of the columns."
    ],
    links: [
      { label: "Dynamic Tables", icon: "table", path: (cid) => Helpers.company_table_configs_path(cid) },
      { label: "Dynamic Properties", icon: "settings_applications", path: (cid) => Helpers.company_property_mappings_path(cid) },
      { label: "Categories", icon: "category", path: (cid) => Helpers.company_categories_path(cid) }
    ]
  },
  tax_codes: {
    purpose: "Define the tax rates products and services use at checkout.",
    how: [
      "Tax Config owns the default rate; a record can override it.",
      "A code applies to the line, so one invoice can mix rates.",
      "Changing a rate does not rewrite invoices already issued."
    ],
    links: [
      { label: "Tax Data", icon: "calculate", path: (cid) => Helpers.company_tax_path(cid) },
      { label: "Tax Config", icon: "tune", path: (cid) => Helpers.company_tax_config_path(cid) },
      { label: "Products", icon: "inventory_2", path: (cid) => Helpers.company_products_path(cid) }
    ]
  },
  taxes: {
    purpose: "Report the tax collected and paid in a date range, by code.",
    how: [
      "Switch between sales invoices, purchases, and stock exports.",
      "Totals follow the selected range and the company clock.",
      "Only recorded tax is shown; nothing is estimated."
    ],
    links: [
      { label: "Tax Codes", icon: "percent", path: (cid) => Helpers.company_tax_codes_path(cid) },
      { label: "Invoices", icon: "receipt_long", path: (cid) => Helpers.company_invoices_path(cid) },
      { label: "Purchases", icon: "shopping_cart", path: (cid) => Helpers.company_purchases_path(cid) }
    ]
  },
  attendance_configs: {
    purpose: "Set each branch's geofence and how its check-in logs are resolved.",
    how: [
      "The geofence radius decides whether a mobile check-in is accepted.",
      "The resolution strategy pairs check-ins or spans first to last.",
      "Saving a config writes a log entry you can review."
    ],
    links: [
      { label: "Attendance Config Logs", icon: "history", path: (cid) => Helpers.company_attendance_config_logs_path(cid) },
      { label: "Branches", icon: "apartment", path: (cid) => Helpers.company_branches_path(cid) },
      { label: "Attendance Logs", icon: "receipt_long", path: (cid) => Helpers.company_attendance_logs_path(cid) }
    ]
  },
  attendance_days: {
    purpose: "See the resolved daily attendance for each employee.",
    how: [
      "Days are built from raw check-in logs by the branch strategy.",
      "Late, half-day, and under-hours flags come from the shift policy.",
      "A missing checkout leaves the day open for review."
    ],
    links: [
      { label: "Attendance Logs", icon: "receipt_long", path: (cid) => Helpers.company_attendance_logs_path(cid) },
      { label: "Attendance Months", icon: "calendar_view_month", path: (cid) => Helpers.company_attendance_months_path(cid) },
      { label: "Attendance Requests", icon: "approval", path: (cid) => Helpers.company_attendance_requests_path(cid) }
    ]
  },
  attendance_requests: {
    purpose: "Review manual attendance requests and approve the valid ones.",
    how: [
      "Approving a request creates or corrects the employee's attendance day.",
      "Rejecting keeps the request and its reason for the record."
    ],
    links: [
      { label: "Attendance Days", icon: "badge", path: (cid) => Helpers.company_attendance_days_path(cid) },
      { label: "Employees", icon: "groups", path: (cid) => Helpers.company_employees_path(cid) },
      { label: "Notifications", icon: "notifications", path: (cid) => Helpers.company_notifications_path(cid) }
    ]
  },
  kpi_configs: {
    purpose: "Define the rules the company uses to score employee performance.",
    how: [
      "Each rule sets a metric, target, weight, and period.",
      "Scope a rule to a branch, department, role, or category.",
      "A rule with no target shows the number without scoring it."
    ],
    links: [
      { label: "Performance", icon: "leaderboard", path: (cid) => Helpers.company_performance_index_path(cid) },
      { label: "Employees", icon: "groups", path: (cid) => Helpers.company_employees_path(cid) },
      { label: "Branches", icon: "apartment", path: (cid) => Helpers.company_branches_path(cid) }
    ]
  },
  payrolls: {
    purpose: "Generate and review monthly pay from each employee's attendance month.",
    how: [
      "Draft rows can be regenerated; approved and paid rows are frozen.",
      "Amounts come from the payroll config and the attendance summary.",
      "Employees see their own approved or paid rows on mobile."
    ],
    links: [
      { label: "Attendance Months", icon: "calendar_view_month", path: (cid) => Helpers.company_attendance_months_path(cid) },
      { label: "Payroll Config", icon: "tune", path: (cid) => Helpers.company_payroll_config_path(cid) },
      { label: "Employees", icon: "groups", path: (cid) => Helpers.company_employees_path(cid) }
    ]
  },
  performance: {
    purpose: "Compare employee KPI scores for the selected period and scope.",
    how: [
      "Scores come from active KPI rules; no rule means no score.",
      "Orders without an employee are unattributed and excluded.",
      "Scores are computed on demand and are not stored."
    ],
    links: [
      { label: "KPI Settings", icon: "tune", path: (cid) => Helpers.company_kpi_configs_path(cid) },
      { label: "Employees", icon: "groups", path: (cid) => Helpers.company_employees_path(cid) },
      { label: "Orders", icon: "order_approve", path: (cid) => Helpers.company_orders_path(cid) }
    ]
  },
  scheduled_shifts: {
    purpose: "Roster which employee works which shift on each date.",
    how: [
      "A shift applies one template to one employee on one date.",
      "Check-in moves the shift from scheduled to active, then completed."
    ],
    links: [
      { label: "Shift Templates", icon: "schedule", path: (cid) => Helpers.company_shift_templates_path(cid) },
      { label: "Attendance Logs", icon: "receipt_long", path: (cid) => Helpers.company_attendance_logs_path(cid) },
      { label: "Employees", icon: "groups", path: (cid) => Helpers.company_employees_path(cid) }
    ]
  },
  shift_templates: {
    purpose: "Define reusable shifts with start, end, grace, and unpaid break.",
    how: [
      "Templates are applied to employees on dates by creating a shift.",
      "Grace and break values feed the daily attendance calculation."
    ],
    links: [
      { label: "Shifts", icon: "calendar_month", path: (cid) => Helpers.company_scheduled_shifts_path(cid) },
      { label: "Attendance Days", icon: "badge", path: (cid) => Helpers.company_attendance_days_path(cid) },
      { label: "Employees", icon: "groups", path: (cid) => Helpers.company_employees_path(cid) }
    ]
  },
  attendance_config_logs: {
    purpose: "Audit changes to branch attendance settings.",
    how: [
      "Each save records the actor, time, and changed values.",
      "Logs are read-only and keep the before and after values."
    ],
    links: [
      { label: "Attendance Configs", icon: "gps_fixed", path: (cid) => Helpers.company_attendance_configs_path(cid) },
      { label: "Branches", icon: "apartment", path: (cid) => Helpers.company_branches_path(cid) },
      { label: "Attendance Logs", icon: "receipt_long", path: (cid) => Helpers.company_attendance_logs_path(cid) }
    ]
  },
  attendance_logs: {
    purpose: "Inspect the raw, immutable check-in and check-out events.",
    how: [
      "Logs record time, location, Wi-Fi, and device fingerprint.",
      "Logs are never edited; corrections happen through attendance requests."
    ],
    links: [
      { label: "Attendance Days", icon: "badge", path: (cid) => Helpers.company_attendance_days_path(cid) },
      { label: "Attendance Configs", icon: "gps_fixed", path: (cid) => Helpers.company_attendance_configs_path(cid) },
      { label: "Employees", icon: "groups", path: (cid) => Helpers.company_employees_path(cid) }
    ]
  },
  attendance_months: {
    purpose: "See each employee's monthly attendance rollup, ready for payroll.",
    how: [
      "The rollup sums days into worked, late, overtime, and absent minutes.",
      "Collect rebuilds the month from the current daily records.",
      "Payroll reads this row; editing days changes the next generation."
    ],
    links: [
      { label: "Payroll Data", icon: "payments", path: (cid) => Helpers.company_payroll_path(cid) },
      { label: "Attendance Days", icon: "badge", path: (cid) => Helpers.company_attendance_days_path(cid) },
      { label: "Employees", icon: "groups", path: (cid) => Helpers.company_employees_path(cid) }
    ]
  },
  calendars: {
    purpose: "See events on a month, week, or day board and open them in place.",
    how: [
      "The board follows the company clock and the anchor date.",
      "Creating from the board opens the event form with the clicked slot.",
      "An event appears on the board at its scheduled start time."
    ],
    links: [
      { label: "Events", icon: "event", path: (cid) => Helpers.company_events_path(cid) },
      { label: "Facilities", icon: "meeting_room", path: (cid) => Helpers.company_facilities_path(cid) },
      { label: "Event Configs", icon: "tune", path: (cid) => Helpers.company_event_configs_path(cid) }
    ]
  },
  event_config_logs: {
    purpose: "Audit changes to event category settings.",
    how: [
      "Each save records the actor, time, and changed values.",
      "Logs are read-only and keep the before and after values."
    ],
    links: [
      { label: "Event Configs", icon: "tune", path: (cid) => Helpers.company_event_configs_path(cid) },
      { label: "Events", icon: "event", path: (cid) => Helpers.company_events_path(cid) },
      { label: "Categories", icon: "category", path: (cid) => Helpers.company_categories_path(cid) }
    ]
  },
  exams: {
    purpose: "Build timed assessments from the question bank and assign them to employees.",
    how: [
      "Draft exams cannot be assigned; publish them first.",
      "Each attempt snapshots its questions, so later edits never rewrite one.",
      "Archived exams can be finished but not started."
    ],
    links: [
      { label: "Question Bank", icon: "help", path: (cid) => Helpers.company_questions_path(cid) },
      { label: "My Exams", icon: "assignment", path: (cid) => Helpers.company_my_exams_path(cid) },
      { label: "Employees", icon: "groups", path: (cid) => Helpers.company_employees_path(cid) }
    ]
  },
  my_exams: {
    purpose: "Take the exams assigned to you and see your past results.",
    how: [
      "An attempt is timed; submitting after the deadline is rejected.",
      "Retakes appear when attempts remain after a graded or expired try.",
      "You see your score and pass state once grading finishes."
    ],
    links: [
      { label: "Notifications", icon: "notifications", path: (cid) => Helpers.company_notifications_path(cid) },
      { label: "My Profile", icon: "person", path: () => Helpers.myProfilePath() },
      { label: "Help Center", icon: "help", path: (cid) => Helpers.company_company_tickets_path(cid) }
    ]
  },
  questions: {
    purpose: "Maintain the reusable question bank that exams are built from.",
    how: [
      "Single-choice and true/false questions need exactly one correct answer.",
      "Text questions are graded manually with a model answer.",
      "Questions belong to a category for filtering and reporting."
    ],
    links: [
      { label: "Exams", icon: "quiz", path: (cid) => Helpers.company_exams_path(cid) },
      { label: "Categories", icon: "category", path: (cid) => Helpers.company_categories_path(cid) }
    ]
  },
}
