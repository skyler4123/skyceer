# frozen_string_literal: true

require "rails_helper"

# Browser reminders are long-period, client-side reminders. They borrow the
# idea of a recurring job (a method that runs every so often, or at a time of
# day) but are an independent system, not a frontend copy of the backend
# scheduler. They mount on the company web and company mobile layouts only.
# `runDue(now, key)` is the deterministic test hook: it evaluates the registry
# as if the clock read `now` (epoch ms) and returns how many reminders fired.
RSpec.feature "Browser reminders", type: :feature, js: true do
  let(:company) { create(:company) }
  let(:owner) { company.user }
  let!(:employee) { company.employees.find_by(user: owner) }
  let(:demo_text) { "Demo reminder: this message appears on the browser schedule." }

  before do
    company.update!(timezone: :plus_7)
    sign_in(owner)
    seed_client_cache!
  end

  def seed_client_cache!
    page.execute_script("localStorage.clear()")

    company_data = JSON.parse(company.to_json).merge(
      "property_mappings" => company.property_mappings.reset.map { |pm| JSON.parse(pm.to_json) },
      "table_configs" => company.table_configs.reset.map { |tc| JSON.parse(tc.to_json) },
      "categories" => company.categories.reset.map { |c| JSON.parse(c.to_json) },
      "branches" => [],
      "departments" => [],
      "roles" => []
    )

    payload = {
      user: JSON.parse(owner.to_json),
      companies: [ company_data ],
      enums: {},
      employees: []
    }

    page.execute_script("localStorage.setItem('client_cache_data', arguments[0])", payload.to_json)
    page.execute_script("localStorage.setItem('client_cache_version', 'forced')")
    page.execute_script("localStorage.setItem('languageCode', 'en')")
    page.execute_script("document.cookie = 'client_cache_version=forced; path=/'")
    page.execute_script("document.cookie = 'language_code=en; path=/'")
  end

  def reminder_run(epoch_ms, key = nil)
    controller = "window.Stimulus.getControllerForElementAndIdentifier(document.body, 'reminder')"
    key_arg = key ? ", '#{key}'" : ""
    page.evaluate_script("#{controller}.runDue(#{epoch_ms}#{key_arg})")
  end

  def clear_toasts
    page.execute_script("document.querySelectorAll('.toastify').forEach((el) => el.remove())")
  end

  scenario "shows the daily reminder once on web and not again after reload" do
    visit company_brands_path(company)
    expect(page).to have_selector("header", wait: 10)
    expect(page).to have_selector(".toastify", text: demo_text, wait: 10)

    visit company_brands_path(company)
    expect(page).to have_selector("header", wait: 10)
    expect(page).to have_no_selector(".toastify", text: demo_text, wait: 2)
  end

  scenario "shows the daily reminder on mobile too" do
    visit mobile_company_home_path(company)
    expect(page).to have_selector(".toastify", text: demo_text, wait: 10)
  end

  scenario "never shows a web-only reminder on mobile" do
    visit mobile_company_home_path(company)
    expect(page).to have_selector("header", wait: 10)
    clear_toasts
    expect(reminder_run(Time.utc(2030, 1, 15, 1, 0).to_i * 1000, "demo_interval")).to eq(0)
  end

  scenario "fires the 4-hour reminder once per slot on web" do
    visit company_brands_path(company)
    expect(page).to have_selector("header", wait: 10)
    clear_toasts

    now = Time.utc(2030, 1, 15, 1, 0).to_i * 1000
    expect(reminder_run(now, "demo_interval")).to eq(1)
    expect(reminder_run(now, "demo_interval")).to eq(0)
  end

  scenario "uses the company clock for a 9am reminder, not the browser clock" do
    visit company_brands_path(company)
    expect(page).to have_selector("header", wait: 10)
    clear_toasts

    before_nine = Time.utc(2030, 1, 15, 1, 59).to_i * 1000 # 08:59 at UTC+7
    late = Time.utc(2030, 1, 15, 2, 30).to_i * 1000       # 09:30 at UTC+7

    expect(reminder_run(before_nine, "demo_nine_am")).to eq(0)
    expect(reminder_run(late, "demo_nine_am")).to eq(1)
    expect(reminder_run(late, "demo_nine_am")).to eq(0)
  end

  scenario "greets the workday at 9am on the company clock" do
    visit company_brands_path(company)
    expect(page).to have_selector("header", wait: 10)
    clear_toasts

    before_nine = Time.utc(2032, 1, 15, 1, 59).to_i * 1000 # 08:59 at UTC+7
    late = Time.utc(2032, 1, 15, 2, 30).to_i * 1000       # 09:30 at UTC+7

    expect(reminder_run(before_nine, "workday_greeting")).to eq(0)
    expect(reminder_run(late, "workday_greeting")).to eq(1)
    expect(page).to have_selector(
      ".toastify", text: "Good morning. Welcome to a new workday. Have a nice day.", wait: 5
    )
    expect(page.evaluate_script("getComputedStyle(document.querySelector('.toastify')).pointerEvents")).to eq("none")
    expect(reminder_run(late, "workday_greeting")).to eq(0)
  end

  scenario "greets the workday in the selected language" do
    page.execute_script("localStorage.setItem('languageCode', 'vi')")
    page.execute_script("document.cookie = 'language_code=vi; path=/'")

    visit company_brands_path(company)
    expect(page).to have_selector("header", wait: 10)
    clear_toasts

    late = Time.utc(2032, 1, 16, 2, 30).to_i * 1000 # 09:30 at UTC+7

    expect(reminder_run(late, "workday_greeting")).to eq(1)
    expect(page).to have_selector(
      ".toastify", text: "Chào buổi sáng. Chào mừng ngày làm việc mới. Chúc bạn một ngày tốt lành.", wait: 5
    )
  end

  scenario "fires the system referral reminder for an owner with no granted referrals" do
    visit company_brands_path(company)
    expect(page).to have_selector("header", wait: 10)
    clear_toasts

    slot = Time.utc(2033, 1, 15, 0, 30).to_i * 1000 # 07:30 at UTC+7, inside the 06:00 slot
    expect(reminder_run(slot, "system_referral_invite")).to eq(1)
    expect(page).to have_selector(
      ".toastify", text: "Share your referral code today", wait: 10
    )
    expect(page).to have_selector(
      ".toastify a[href='/system_referral']", text: "Open Referral page", wait: 10
    )
    expect(reminder_run(slot, "system_referral_invite")).to eq(0)

    click_link "Open Referral page"
    expect(page).to have_current_path(system_referral_path)
    expect(page).to have_no_selector(".toastify a[href='/system_referral']", wait: 3)
  end

  scenario "does not fire the system referral reminder after a granted referral" do
    referral = SystemReferrals::CodeService.ensure_for(owner)
    appointment = create(:system_referral_appointment,
      system_referral: referral, referrer_user: owner, granted_at: Time.current)

    visit company_brands_path(company)
    expect(page).to have_selector("header", wait: 10)
    clear_toasts

    slot = Time.utc(2033, 1, 16, 0, 30).to_i * 1000
    reminder_run(slot, "system_referral_invite")
    expect(page).to have_no_selector(".toastify", text: "Share your referral code today", wait: 3)
    expect(appointment).to be_present
  end

  scenario "does not fire the system referral reminder for employee users" do
    employee_user = create(:user)
    create(:employee, company: company, user: employee_user)
    sign_in(employee_user)

    page.execute_script("localStorage.clear()")
    company_data = JSON.parse(company.to_json).merge(
      "property_mappings" => company.property_mappings.reset.map { |pm| JSON.parse(pm.to_json) },
      "table_configs" => company.table_configs.reset.map { |tc| JSON.parse(tc.to_json) },
      "categories" => company.categories.reset.map { |c| JSON.parse(c.to_json) },
      "branches" => [],
      "departments" => [],
      "roles" => []
    )
    payload = {
      user: JSON.parse(employee_user.to_json),
      companies: [ company_data ],
      enums: {},
      employees: []
    }
    page.execute_script("localStorage.setItem('client_cache_data', arguments[0])", payload.to_json)
    page.execute_script("localStorage.setItem('client_cache_version', 'forced')")
    page.execute_script("localStorage.setItem('languageCode', 'en')")
    page.execute_script("document.cookie = 'client_cache_version=forced; path=/'")
    page.execute_script("document.cookie = 'language_code=en; path=/'")

    visit root_path
    expect(page).to have_selector("header", wait: 10)
    clear_toasts

    slot = Time.utc(2033, 1, 17, 0, 30).to_i * 1000
    reminder_run(slot, "system_referral_invite")
    expect(page).to have_no_selector(".toastify", text: "Share your referral code today", wait: 3)
  end

  scenario "skips a broken registration instead of breaking the page" do
    visit company_brands_path(company)
    expect(page).to have_selector("header", wait: 10)

    result = page.evaluate_script(<<~JS)
      (() => {
        const controller = window.Stimulus.getControllerForElementAndIdentifier(document.body, "reminder")
        const triggers = controller.constructor.demoTriggers
        triggers.push({ key: "demo_bad_entry", every: { moons: 1 }, method: "demoNotify", surface: "both", clock: "local" })
        triggers.push({ key: "demo_bad_method", every: { hours: 1 }, method: "doesNotExist", surface: "both", clock: "local" })
        triggers.push(null)
        const now = Date.UTC(2031, 0, 15, 3, 0, 0)
        const fired = [controller.runDue(now, "demo_bad_entry"), controller.runDue(now, "demo_bad_method")]
        const valid = controller.runDue(now, "demo_nine_am")
        triggers.pop()
        triggers.pop()
        triggers.pop()
        return { fired: fired, valid: valid }
      })()
    JS

    expect(result["fired"]).to eq([ 0, 0 ])
    expect(result["valid"]).to eq(1)
  end

  scenario "fires a local reminder after the client cache arrives on a first visit" do
    page.execute_script("localStorage.removeItem('client_cache_data')")
    page.execute_script("localStorage.setItem('client_cache_sync_count', '0')")
    page.execute_script("localStorage.removeItem('reminder:demo_daily')")

    visit company_brands_path(company)
    expect(page).to have_selector(".toastify", text: demo_text, wait: 10)
  end
end
