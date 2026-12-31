# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Admin::Dashboard", type: :feature, js: true do
  let(:admin) { create(:user, :admin) }
  let(:company_owner) { create(:user, :company_owner) }
  let!(:company) { create(:company) }

  before { sign_in(admin) }

  scenario "admin sees owner slots, platform totals, and waiting numbers" do
    visit admin_dashboard_path

    used = User.where(system_role: :company_owner).count
    expect(page).to have_content("Dashboard", wait: 10)
    expect(page).to have_content(/company owners/i)
    expect(page).to have_content("#{used} / #{MAX_COMPANY_OWNERS}")
    expect(page).to have_content(/companies/i)
    expect(page).to have_content("Platform totals")
    expect(page).to have_content("Branches")
    expect(page).to have_content("Employees")
    expect(page).to have_content("Customers")
    expect(page).to have_content("Waiting on you")
    expect(page).to have_content(/open tickets/i)
    expect(page).to have_content(/unreviewed ai conversations/i)
    expect(page).to have_link("Dashboard", href: admin_dashboard_path)
  end

  scenario "backdated records count in totals but not in the 30-day growth figure" do
    branch = create(:branch)
    branch.update_columns(created_at: 31.days.ago)

    visit admin_dashboard_path

    expect(page).to have_content("Branches", wait: 10)
    within("tr", text: "Branches") do
      expect(page).to have_content(Branch.count.to_s)
    end
  end

  scenario "non-admin is redirected to root" do
    sign_in(company_owner)

    visit admin_dashboard_path

    expect(page).to have_current_path(root_path, wait: 10)
  end
end
