require "rails_helper"

RSpec.feature "Select new-record shortcuts", type: :feature, js: true do
  NEW_LINK_PAGES = [
    { label: "employees new", path: :new_company_employee_path, href: :new_company_branch_path, text: "New Branch" },
    { label: "employee groups new", path: :new_company_employee_group_path, href: :new_company_branch_path, text: "New Branch" },
    { label: "events new", path: :new_company_event_path, href: :new_company_branch_path, text: "New Branch" },
    { label: "facilities new", path: :new_company_facility_path, href: :new_company_branch_path, text: "New Branch" },
    { label: "warehouses new", path: :new_company_warehouse_path, href: :new_company_branch_path, text: "New Branch" },
    { label: "refunds new", path: :new_company_refund_path, href: :new_company_customer_path, text: "New Customer" },
    { label: "orders new", path: :new_company_order_path, href: :new_company_employee_path, text: "New Employee" },
    { label: "purchases new", path: :new_company_purchase_path, href: :new_company_supplier_path, text: "New Supplier" },
    { label: "tickets new", path: :new_company_ticket_path, href: :new_company_supplier_path, text: "New Supplier" },
    { label: "stock adjustments new", path: :new_company_stock_adjustment_path, href: :new_company_warehouse_path, text: "New Warehouse" },
    { label: "stock exports new", path: :new_company_stock_export_path, href: :new_company_warehouse_path, text: "New Warehouse" },
    { label: "stock imports new", path: :new_company_stock_import_path, href: :new_company_warehouse_path, text: "New Warehouse" },
    { label: "stock transfers new", path: :new_company_stock_transfer_path, href: :new_company_warehouse_path, text: "New Warehouse", count: 2 }
  ].freeze

  EDIT_LINK_PAGES = [
    { label: "employees edit", factory: :employee, path: :edit_company_employee_path, href: :new_company_branch_path, text: "New Branch" },
    { label: "employee groups edit", factory: :employee_group, path: :edit_company_employee_group_path, href: :new_company_branch_path, text: "New Branch" },
    { label: "facilities edit", factory: :facility, path: :edit_company_facility_path, href: :new_company_branch_path, text: "New Branch" },
    { label: "warehouses edit", factory: :warehouse, path: :edit_company_warehouse_path, href: :new_company_branch_path, text: "New Branch" },
    { label: "orders edit", factory: :order, path: :edit_company_order_path, href: :new_company_employee_path, text: "New Employee" },
    { label: "purchases edit", factory: :purchase, path: :edit_company_purchase_path, href: :new_company_supplier_path, text: "New Supplier" },
    { label: "tickets edit", factory: :ticket, path: :edit_company_ticket_path, href: :new_company_supplier_path, text: "New Supplier" },
    { label: "stock transfers edit", factory: :stock_transfer, path: :edit_company_stock_transfer_path, href: :new_company_warehouse_path, text: "New Warehouse", count: 2 }
  ].freeze

  let(:company) { create(:company) }
  let(:owner) { company.user }
  let!(:owner_employee) { company.employees.find_by(user: owner) }

  before do
    sign_in(owner)
    page.execute_script("localStorage.clear()")
    seed_client_cache
  end

  def seed_client_cache
    company_data = JSON.parse(company.to_json).merge(
      "property_mappings" => company.property_mappings.as_json,
      "table_configs" => company.table_configs.as_json,
      "categories" => company.categories.as_json,
      "branches" => company.branches.as_json,
      "departments" => company.departments.as_json,
      "roles" => company.roles.as_json,
      "workflows" => company.workflows.as_json
    )

    payload = {
      user: JSON.parse(owner.to_json),
      companies: [ company_data ],
      enums: {},
      employees: owner_employee ? [ JSON.parse(owner_employee.to_json) ] : []
    }

    page.execute_script("localStorage.setItem('client_cache_data', arguments[0])", payload.to_json)
    page.execute_script("localStorage.setItem('client_cache_version', 'forced')")
    page.execute_script("document.cookie = 'client_cache_version=forced; path=/'")
  end

  def expect_new_link(href:, text:, count: 1)
    expect(page).to have_selector("a[href='#{href}']", text: text, count: count, wait: 10)
  end

  NEW_LINK_PAGES.each do |entry|
    scenario "shows the New #{entry[:text].delete_prefix('New ')} link on the #{entry[:label]} page" do
      visit public_send(entry[:path], company)

      expect_new_link(
        href: public_send(entry[:href], company),
        text: entry[:text],
        count: entry[:count] || 1
      )
    end
  end

  EDIT_LINK_PAGES.each do |entry|
    scenario "shows the New #{entry[:text].delete_prefix('New ')} link on the #{entry[:label]} page" do
      record = if entry[:factory] == :stock_transfer
        warehouse = create(:warehouse, company: company)
        create(:stock_transfer, company: company, warehouse: warehouse, product: create(:product, company: company))
      elsif entry[:factory] == :order
        create(:order, company: company, customer: create(:customer, company: company))
      else
        create(entry[:factory], company: company)
      end
      visit public_send(entry[:path], company, record)

      expect_new_link(
        href: public_send(entry[:href], company),
        text: entry[:text],
        count: entry[:count] || 1
      )
    end
  end

  scenario "shows the New Category and New Customer links on the refunds edit page" do
    refund = create(:refund, company: company)
    visit edit_company_refund_path(company, refund)

    expect_new_link(href: new_company_category_path(company, resource_name: "refunds"), text: "New Category")
    expect_new_link(href: new_company_customer_path(company), text: "New Customer")
  end

  scenario "shows the New Category link in the event creation modal" do
    visit company_calendar_path(company)
    find("[data-date]", match: :first, wait: 10).click

    expect_new_link(href: new_company_category_path(company, resource_name: "events"), text: "New Category")
    expect_new_link(href: new_company_branch_path(company), text: "New Branch")
  end

  scenario "clicking New Branch opens the branch form" do
    visit new_company_employee_path(company)

    find("a[href='#{new_company_branch_path(company)}']", text: "New Branch", wait: 10).click

    expect(page).to have_current_path(new_company_branch_path(company), wait: 10)
    expect(page).to have_selector('input[name="branch[name]"]', wait: 10)
  end
end
