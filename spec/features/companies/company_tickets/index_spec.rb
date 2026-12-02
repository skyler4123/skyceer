require "rails_helper"

RSpec.feature "Companies::CompanyTickets Index", type: :feature, js: true do
  let(:company) { create(:company) }
  let(:owner) { company.user }
  let(:owner_employee) { company.employees.find_by(business_type: "owner") }
  let!(:ticket) do
    CompanyTicket.create!(company: company, employee: owner_employee,
      name: "Printer is down", ticket_category: :technical, priority: :urgent)
  end

  before do
    sign_in(owner)
    cache_client_data(owner)
  end

  def press_escape
    page.driver.browser.action.send_keys(:escape).perform
  end

  def cache_client_data(user)
    page.execute_script("localStorage.clear()")

    company_data = JSON.parse(company.to_json).merge(
      "property_mappings" => company.property_mappings.reset.map { |pm| JSON.parse(pm.to_json) },
      "table_configs" => company.table_configs.reset.map { |tc| JSON.parse(tc.to_json) },
      "categories" => company.categories.reset.map { |c| JSON.parse(c.to_json) },
      "branches" => [],
      "departments" => [],
      "roles" => []
    )

    page.execute_script("localStorage.setItem('client_cache_data', arguments[0])",
      { user: JSON.parse(user.to_json), companies: [ company_data ], enums: {}, employees: [] }.to_json)
    page.execute_script("localStorage.setItem('client_cache_version', 'forced')")
    page.execute_script("document.cookie = 'client_cache_version=forced; path=/'")
  end

  scenario "lists tickets with status, priority and open count" do
    visit company_company_tickets_path(company)

    expect(page).to have_selector("table", wait: 10)
    expect(page).to have_content("Printer is down", wait: 10)
    expect(page).to have_content("Urgent")
    expect(page).to have_content("Open")
    expect(page).to have_content("Only me")
  end

  scenario "explains the page from the title help icon" do
    visit company_company_tickets_path(company)

    expect(page).to have_selector("button[aria-label='About this page']", wait: 10)
    find("button[aria-label='About this page']").click

    expect(page).to have_selector("[data-popover-panel]", wait: 5)
    expect(page).to have_content("Ask Skyceer support for help and track every request until it is resolved.")
    expect(page).to have_content(/how it works/i)
    expect(page).to have_current_path(company_company_tickets_path(company))
    expect(page).to have_content("Printer is down")

    within("[data-popover-panel]") do
      expect(page).to have_link("Browse FAQ", href: company_faq_path(company))
      expect(page).to have_link("New Ticket", href: new_company_company_ticket_path(company))
    end
  end

  scenario "keeps the FAQ shortcut out of the page body" do
    visit company_company_tickets_path(company)

    expect(page).to have_selector("button[aria-label='About this page']", wait: 10)
    expect(page).to have_no_content("Need a quick answer?")
    expect(page).to have_no_link("Browse FAQ")
  end

  scenario "closes the page help panel when clicking outside" do
    visit company_company_tickets_path(company)

    find("button[aria-label='About this page']", wait: 10).click
    expect(page).to have_selector("[data-popover-panel]", wait: 5)

    find("div.p-4.overflow-y-auto").click(x: 5, y: 5)

    expect(page).to have_no_selector("[data-popover-panel]", wait: 5)
  end

  scenario "closes the page help panel with Escape" do
    visit company_company_tickets_path(company)

    trigger = find("button[aria-label='About this page']", wait: 10)
    trigger.click
    expect(page).to have_selector("[data-popover-panel]", wait: 5)
    expect(trigger["aria-expanded"]).to eq("true")

    press_escape

    expect(page).to have_no_selector("[data-popover-panel]", wait: 5)
    expect(trigger["aria-expanded"]).to eq("false")
    expect(page.evaluate_script("document.activeElement?.getAttribute('aria-label')")).to eq("About this page")
  end

  scenario "keeps the page help panel inside a narrow screen" do
    original = page.driver.browser.manage.window.size
    page.driver.browser.manage.window.resize_to(400, 700)

    visit company_company_tickets_path(company)
    find("button[aria-label='About this page']", wait: 10).click
    expect(page).to have_selector("[data-popover-panel]", wait: 5)

    inner_width = page.evaluate_script("window.innerWidth")
    inner_height = page.evaluate_script("window.innerHeight")
    bounds = page.evaluate_script(<<~JS)
      (() => {
        const rect = document.querySelector("[data-popover-panel]").getBoundingClientRect()
        return { left: rect.left, right: rect.right, top: rect.top, bottom: rect.bottom }
      })()
    JS

    expect(bounds["left"]).to be >= 0
    expect(bounds["right"]).to be <= inner_width
    expect(bounds["top"]).to be >= 0
    expect(bounds["bottom"]).to be <= inner_height
  ensure
    page.driver.browser.manage.window.resize_to(original.width, original.height)
  end

  scenario "filters by status" do
    visit company_company_tickets_path(company)
    expect(page).to have_content("Printer is down", wait: 10)

    select "Resolved", from: "status"
    click_button "Search"

    expect(page).to have_current_path(/status=resolved/, wait: 10)
    expect(page).not_to have_content("Printer is down")
  end

  scenario "shows Mine only filter and Raised by column" do
    visit company_company_tickets_path(company)
    expect(page).to have_content("Printer is down", wait: 10)

    expect(page).to have_unchecked_field("Mine only")
    expect(page).to have_content("Raised by")
  end

  scenario "filters to only the current employee tickets with Mine only" do
    other = create(:employee, company: company)
    CompanyTicket.create!(company: company, employee: other,
      name: "Other printer", ticket_category: :technical)

    visit company_company_tickets_path(company)
    expect(page).to have_content("Printer is down", wait: 10)
    expect(page).to have_content("Other printer", wait: 10)

    check "Mine only"
    click_button "Search"

    expect(page).to have_current_path(/mine=1/, wait: 10)
    expect(page).to have_content("Printer is down", wait: 10)
    expect(page).not_to have_content("Other printer")
  end

  scenario "shows the everyone badge on a company-wide ticket" do
    CompanyTicket.create!(company: company, employee: owner_employee,
      name: "Shared printer", visibility: :company_wide)

    visit company_company_tickets_path(company)

    expect(page).to have_content("Shared printer", wait: 10)
    expect(page).to have_content("Everyone", wait: 10)
  end

  scenario "hides another employee's private ticket from a reader" do
    reader = grant_company_ticket_permissions(create(:employee, company: company), :read)
    other = create(:employee, company: company)
    CompanyTicket.create!(company: company, employee: reader, name: "My private")
    CompanyTicket.create!(company: company, employee: other, name: "Other private")
    CompanyTicket.create!(company: company, employee: other, name: "Other shared",
      visibility: :company_wide)

    sign_in(reader.user)
    cache_client_data(reader.user)
    visit company_company_tickets_path(company)

    expect(page).to have_content("My private", wait: 10)
    expect(page).to have_content("Other shared", wait: 10)
    expect(page).not_to have_content("Other private")
    expect(page).not_to have_content("Printer is down")
  end

  scenario "lets the company owner see another employee's private ticket" do
    other = create(:employee, company: company)
    CompanyTicket.create!(company: company, employee: other, name: "Other private")

    visit company_company_tickets_path(company)

    expect(page).to have_content("Other private", wait: 10)
    expect(page).to have_content("Only me", wait: 10)
  end
end
