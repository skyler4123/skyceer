require "rails_helper"

RSpec.feature "Companies::StoredFiles Multi-provider replication", type: :feature, js: true do
  let(:company) { create(:company) }
  let(:owner) { company.user }

  before do
    stub_const("STORED_FILE_ACTIVE_PROVIDERS", %i[test local])
    stub_const("STORED_FILE_FALLBACK_PROVIDER", nil)

    sign_in(owner)

    page.execute_script("localStorage.clear()")

    company_data = JSON.parse(company.to_json).merge(
      "property_mappings" => [],
      "table_configs" => [],
      "categories" => [],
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
    page.execute_script("document.cookie = 'client_cache_version=forced; path=/'")
  end

  scenario "uploaded file replicates to the second provider and downloads resolve", :active_job do
    folder = Folder.create!(company: company, name: "Replica-#{SecureRandom.hex(3)}")

    visit company_folder_path(company, folder)
    expect(page).to have_content(folder.name, wait: 10)

    attach_file "file", Rails.root.join("faker/files/Untitled document.txt")

    expect(page).to have_content("Untitled document.txt", wait: 10)
    created = StoredFile.find_by!(folder: folder, name: "Untitled document.txt")
    # The create callback enqueues replication; perform it deterministically
    # (the enqueue itself is asserted in spec/models/stored_file_spec.rb).
    Storage::ReplicaJob.perform_now(created.id)

    created.reload
    expect(created.local_attachment).to be_attached
    local_blob = created.local_attachment.blob
    test_blob = created.test_attachment.blob
    expect(local_blob.service.exist?(local_blob.key)).to be(true)

    visit company_stored_file_path(company, created)
    expect(page).to have_content(created.name, wait: 10)
    expect(page).to have_link("Download", href: download_company_stored_file_path(company, created))

    accept_confirm do
      click_button "Delete"
    end
    expect(page).to have_current_path(company_folder_path(company, folder), wait: 10)
    expect(StoredFile.exists?(created.id)).to be false

    ActiveStorage::PurgeJob.perform_now(local_blob)
    ActiveStorage::PurgeJob.perform_now(test_blob)
    expect(local_blob.service.exist?(local_blob.key)).to be(false)
    expect(test_blob.service.exist?(test_blob.key)).to be(false)
  end
end
