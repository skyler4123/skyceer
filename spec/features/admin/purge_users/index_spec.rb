require "rails_helper"

RSpec.feature "Admin::PurgeUsers", type: :feature, js: true do
  let(:admin) { create(:user, :admin) }
  let(:company) { create(:company) }
  let(:target_user) { create(:user) }

  def schedule_purge_for(user)
    create(:employee, company: company, user: user)
    Users::AccountErasureService.schedule(user: user)
  end

  scenario "admin sees the sidebar item and the active queue with counts" do
    pending_purge = schedule_purge_for(target_user)
    done_user = create(:user)
    done_purge = schedule_purge_for(done_user)
    Users::AccountErasureService.purge(purge_user: done_purge)

    sign_in(admin)
    visit admin_purge_users_path

    expect(page).to have_link("User Purges", href: admin_purge_users_path, wait: 10)
    expect(page).to have_content("User Purges")
    expect(page).to have_content(target_user.email)
    expect(page).to have_content(company.name)
    expect(page).not_to have_content(done_user.email)

    click_button "Completed"

    expect(page).to have_content("Deleted user", wait: 10)
  end

  scenario "admin cancels a pending purge after confirming" do
    purge = schedule_purge_for(target_user)

    sign_in(admin)
    visit admin_purge_users_path

    expect(page).to have_content(target_user.email, wait: 10)
    click_button "Cancel purge"
    click_button "Yes, cancel purge"

    expect(page).not_to have_content(target_user.email, wait: 10)
    expect(purge.reload.status_cancelled?).to be(true)
    expect(target_user.reload).to be_present
  end

  scenario "admin purges now and retries a dead-letter row" do
    purge_now_row = schedule_purge_for(target_user)
    dead_user = create(:user)
    dead_purge = PurgeUser.create!(user: dead_user, status: :dead_letter, attempts: 5, last_error: "boom")

    sign_in(admin)
    visit admin_purge_users_path

    expect(page).to have_content(target_user.email, wait: 10)
    click_button "Purge now"
    click_button "Yes, purge now"

    expect(page).to have_content("boom", wait: 10)
    click_button "Retry"
    click_button "Yes, retry purge"

    expect(purge_now_row.reload.status_processing?).to be(true)
    expect(dead_purge.reload.status_processing?).to be(true)
    expect(dead_purge.attempts).to eq(0)
  end

  scenario "non-admin user is redirected to root" do
    sign_in(target_user)

    visit admin_purge_users_path

    expect(page).to have_current_path(root_path, wait: 10)
  end
end
