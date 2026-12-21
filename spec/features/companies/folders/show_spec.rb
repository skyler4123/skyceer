require "rails_helper"

RSpec.feature "Companies::Folders Show", type: :feature, js: true do
  let(:company) { create(:company) }
  let(:owner) { company.user }

  before do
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

  scenario "shows folder detail with breadcrumb, children and files" do
    parent = Folder.create!(company: company, name: "Parent-#{SecureRandom.hex(3)}")
    child = Folder.create!(company: company, name: "Child-#{SecureRandom.hex(3)}", parent: parent)
    sf = parent.stored_files.build(company: company, name: "doc-#{SecureRandom.hex(3)}.pdf")
    sf.file.attach(io: StringIO.new("pdfdata"), filename: "doc.pdf", content_type: "application/pdf")
    sf.save!

    visit company_folder_path(company, parent)

    expect(page).to have_content(parent.name, wait: 10)
    expect(page).to have_link("Home", href: company_folders_path(company))
    expect(page).to have_content(child.name)
    expect(page).to have_content(sf.name)
  end

  scenario "uploads a real faker file inside the folder" do
    parent = Folder.create!(company: company, name: "Upload-#{SecureRandom.hex(3)}")

    visit company_folder_path(company, parent)
    expect(page).to have_content(parent.name, wait: 10)

    attach_file "file", Rails.root.join("faker/files/Untitled document.txt")

    expect(page).to have_content("Untitled document.txt", wait: 10)
    created = StoredFile.find_by(folder: parent, name: "Untitled document.txt")
    expect(created).to be_present
    expect(created.file_size).to be > 0
  end

  scenario "Upload Files button opens the file picker" do
    parent = Folder.create!(company: company, name: "Picker-#{SecureRandom.hex(3)}")

    visit company_folder_path(company, parent)
    expect(page).to have_selector('input[type="file"]', wait: 10)

    page.execute_script(<<~JS)
      window.__storagePickerOpened = false
      document.querySelector('input[type="file"]').addEventListener("click", () => {
        window.__storagePickerOpened = true
      })
    JS

    click_button "Upload Files"

    expect(page.evaluate_script("window.__storagePickerOpened")).to be true
  end

  scenario "shows an image thumbnail in cards and a type icon for other files" do
    folder = Folder.create!(company: company, name: "Media-#{SecureRandom.hex(3)}")
    attach_png(folder.stored_files.build(company: company, name: "photo-#{SecureRandom.hex(3)}.png")).save!
    text = folder.stored_files.build(company: company, name: "notes-#{SecureRandom.hex(3)}.txt")
    text.file.attach(io: StringIO.new("hello"), filename: "notes.txt", content_type: "text/plain")
    text.save!

    visit company_folder_path(company, folder)

    expect(page).to have_css("[data-storage-view='cards']", wait: 10)
    expect(page).to have_css("img[data-storage-thumb][src*='/rails/active_storage/representations/']", count: 1)
    expect(page).to have_css("[data-storage-icon='text']", count: 1)
    expect(page).to have_css("[data-storage-icon-fallback]", visible: :all, count: 1)
    expect(page).not_to have_css("[data-storage-icon-fallback]", visible: true)
  end

  scenario "switches between cards and list and remembers the choice" do
    folder = Folder.create!(company: company, name: "Views-#{SecureRandom.hex(3)}")
    attach_png(folder.stored_files.build(company: company, name: "photo.png")).save!

    visit company_folder_path(company, folder)
    expect(page).to have_css("[data-storage-view='cards']", wait: 10)

    click_button "List"

    expect(page).to have_css("[data-storage-view='list']", wait: 10)
    expect(page).to have_css("th", text: /Name/i)
    expect(page).to have_css("th", text: /Modified/i, visible: :all)
    expect(page).to have_css("img[data-storage-thumb]", count: 1)
    expect(page).to have_css("[data-storage-icon-fallback]", visible: :all, count: 1)
    expect(page).not_to have_css("[data-storage-icon-fallback]", visible: true)
    expect(page).to have_css("[data-view='list'][aria-pressed='true']")

    page.refresh

    expect(page).to have_css("[data-storage-view='list']", wait: 10)
  end

  scenario "renders names with markup characters as text" do
    folder = Folder.create!(company: company, name: "Esc-#{SecureRandom.hex(3)}")
    Folder.create!(company: company, name: %(<script>alert("x")</script>), parent: folder)

    visit company_folder_path(company, folder)

    expect(page).to have_content(%(<script>alert("x")</script>), wait: 10)
    expect(page).to have_no_css("[data-storage-panel] script")
  end

  scenario "shows a category icon and a dash for a file without an extension" do
    folder = Folder.create!(company: company, name: "NoExt-#{SecureRandom.hex(3)}")
    sf = folder.stored_files.build(company: company, name: "README")
    sf.file.attach(io: StringIO.new("hello"), filename: "README", content_type: "text/plain")
    sf.save!

    visit company_folder_path(company, folder)
    click_button "List"

    expect(page).to have_css("[data-storage-item='file']", wait: 10)
    expect(page).to have_css("[data-storage-icon='text']")
    expect(page).to have_css("[data-storage-item='file'] td", text: "—")
  end

  scenario "falls back to the category icon when a thumbnail fails to load" do
    folder = Folder.create!(company: company, name: "Broken-#{SecureRandom.hex(3)}")
    attach_png(folder.stored_files.build(company: company, name: "photo.png")).save!

    visit company_folder_path(company, folder)
    expect(page).to have_css("img[data-storage-thumb]", wait: 10)

    page.execute_script("document.querySelector(\"img[data-storage-thumb]\").src = '/missing-thumb.png'")

    expect(page).to have_css("[data-storage-icon-fallback]:not(.hidden)", wait: 10)
  end

  scenario "paginates files and shows the total count in the header" do
    folder = Folder.create!(company: company, name: "Paged-#{SecureRandom.hex(3)}")
    (STORAGE_FILES_PER_PAGE + 1).times do |i|
      sf = folder.stored_files.build(company: company, name: format("file-%02d.txt", i + 1))
      sf.file.attach(io: StringIO.new("data"), filename: sf.name, content_type: "text/plain")
      sf.save!
    end

    visit company_folder_path(company, folder)

    expect(page).to have_css("[data-storage-item='file']", count: STORAGE_FILES_PER_PAGE, wait: 10)
    expect(page).to have_content("#{STORAGE_FILES_PER_PAGE + 1} files")
    expect(page).not_to have_content("file-25.txt")

    within("[data-storage-pagination]") { click_link "2" }

    expect(page).to have_content("file-25.txt", wait: 10)
    expect(page).to have_css("[data-storage-item='file']", count: 1)
  end

  scenario "redirects an out-of-range page to the last real page" do
    folder = Folder.create!(company: company, name: "Stale-#{SecureRandom.hex(3)}")
    (STORAGE_FILES_PER_PAGE + 1).times do |i|
      sf = folder.stored_files.build(company: company, name: format("stale-%02d.txt", i + 1))
      sf.file.attach(io: StringIO.new("data"), filename: sf.name, content_type: "text/plain")
      sf.save!
    end

    visit company_folder_path(company, folder, page: 99)

    expect(page).to have_current_path(company_folder_path(company, folder, page: 2), wait: 10)
    expect(page).to have_content("stale-25.txt")
  end

  scenario "does not render pagination for a folder with only subfolders" do
    folder = Folder.create!(company: company, name: "Subs-#{SecureRandom.hex(3)}")
    Folder.create!(company: company, name: "OnlyChild", parent: folder)

    visit company_folder_path(company, folder)

    expect(page).to have_content("OnlyChild", wait: 10)
    expect(page).not_to have_selector("[data-storage-pagination]")
  end

  scenario "uploads a dropped file" do
    folder = Folder.create!(company: company, name: "Drop-#{SecureRandom.hex(3)}")
    name = "dropped-#{SecureRandom.hex(3)}.txt"

    visit company_folder_path(company, folder)
    expect(page).to have_selector("[data-storage-panel]", wait: 10)

    page.execute_script(<<~JS)
      const dt = new DataTransfer()
      dt.items.add(new File([ "dropped body" ], "#{name}", { type: "text/plain" }))
      const panel = document.querySelector("[data-storage-panel]")
      ;[ "dragenter", "dragover", "drop" ].forEach((type) =>
        panel.dispatchEvent(new DragEvent(type, { bubbles: true, dataTransfer: dt })))
    JS

    expect(page).to have_content(name, wait: 10)
    expect(StoredFile.find_by(folder: folder, name: name)).to be_present
  end

  scenario "shows a helpful empty state in an empty folder" do
    folder = Folder.create!(company: company, name: "Empty-#{SecureRandom.hex(3)}")

    visit company_folder_path(company, folder)

    expect(page).to have_css("[data-storage-empty]", wait: 10)
    expect(page).to have_content("This folder is empty")
    expect(page).to have_button("Upload your first file")
  end

  scenario "deletes an empty folder and returns to the index" do
    parent = Folder.create!(company: company, name: "Gone-#{SecureRandom.hex(3)}")

    visit company_folder_path(company, parent)
    expect(page).to have_content(parent.name, wait: 10)

    accept_confirm do
      click_button "Delete"
    end

    expect(page).to have_current_path(company_folders_path(company), wait: 10)
    expect(Folder.exists?(parent.id)).to be false
  end

  scenario "blocks delete of a non-empty folder" do
    parent = Folder.create!(company: company, name: "Keeper-#{SecureRandom.hex(3)}")
    Folder.create!(company: company, name: "Child-#{SecureRandom.hex(3)}", parent: parent)

    visit company_folder_path(company, parent)
    expect(page).to have_content(parent.name, wait: 10)

    accept_confirm do
      click_button "Delete"
    end

    expect(page).to have_content("not empty", wait: 10)
    expect(page).to have_current_path(company_folder_path(company, parent), wait: 10)
    expect(page).to have_content(parent.name)
    expect(Folder.exists?(parent.id)).to be true
  end

  scenario "creates a child folder through the modal with correct parent" do
    parent = Folder.create!(company: company, name: "Parent-#{SecureRandom.hex(3)}")

    visit company_folder_path(company, parent)
    expect(page).to have_content(parent.name, wait: 10)

    name = "Nested-#{SecureRandom.hex(3)}"
    click_button "New Folder"
    expect(page).to have_selector('input[name="folder[name]"]', wait: 10)
    fill_in "folder[name]", with: name
    click_button "Save Folder"

    expect(page).to have_content(name, wait: 10)
    child = Folder.find_by(company: company, name: name)
    expect(child).to be_present
    expect(child.parent_id).to eq(parent.id)
  end

  scenario "oversize upload creates nothing and stays on the page" do
    parent = Folder.create!(company: company, name: "Capped-#{SecureRandom.hex(3)}")
    big = Tempfile.new([ "big", ".txt" ])
    big.binmode
    big.write("a" * (STORED_FILE_MAX_SIZES_BY_TYPE[:text] + 1))
    big.flush
    big.rewind
    big_path = big.path
    # Tempfile without .txt suffix would fail extension sniffing; rename to keep it real
    txt_path = "#{big_path}.txt"
    FileUtils.mv(big_path, txt_path)

    visit company_folder_path(company, parent)
    expect(page).to have_content(parent.name, wait: 10)

    expect {
      attach_file "file", txt_path
      expect(page).to have_content("too big", wait: 10)
      expect(page).to have_content(parent.name)
    }.not_to change(StoredFile, :count)
  ensure
    FileUtils.rm_f(txt_path)
  end

  scenario "disallowed file type upload creates nothing" do
    parent = Folder.create!(company: company, name: "Strict-#{SecureRandom.hex(3)}")
    sh = Tempfile.new([ "run", ".sh" ])
    sh.write("#!/bin/sh\necho hi")
    sh.flush
    sh.rewind
    sh_path = sh.path
    sh_bin = "#{sh_path}.sh"
    FileUtils.mv(sh_path, sh_bin)

    visit company_folder_path(company, parent)
    expect(page).to have_content(parent.name, wait: 10)

    expect {
      attach_file "file", sh_bin
      expect(page).to have_content("is not allowed", wait: 10)
      expect(page).to have_content(parent.name)
    }.not_to change(StoredFile, :count)
  ensure
    FileUtils.rm_f(sh_bin)
  end

  scenario "uploads a file that fits within the company storage quota" do
    stub_const("STORAGE_QUOTA_LIMIT_BYTES", 10_000)
    parent = Folder.create!(company: company, name: "Roomy-#{SecureRandom.hex(3)}")
    seeded = attach_png(parent.stored_files.build(company: company, name: "seeded.png"))
    seeded.save!
    seeded.update_column(:file_size, 200)

    visit company_folder_path(company, parent)
    expect(page).to have_content(parent.name, wait: 10)

    attach_file "file", Rails.root.join("faker/files/Untitled document.txt")

    expect(page).to have_content("Untitled document.txt", wait: 10)
    expect(StoredFile.find_by(folder: parent, name: "Untitled document.txt")).to be_present
  end

  scenario "rejects an upload that would exceed the company storage quota and stays on the page" do
    stub_const("STORAGE_QUOTA_LIMIT_BYTES", 1_000)
    parent = Folder.create!(company: company, name: "Full-#{SecureRandom.hex(3)}")
    seeded = attach_png(parent.stored_files.build(company: company, name: "seeded.png"))
    seeded.save!
    seeded.update_column(:file_size, 999)

    visit company_folder_path(company, parent)
    expect(page).to have_content(parent.name, wait: 10)

    expect {
      attach_file "file", Rails.root.join("faker/files/Untitled document.txt")
      expect(page).to have_content("storage limit", wait: 10)
      expect(page).to have_content(parent.name)
    }.not_to change(StoredFile, :count)
    expect(StoredFile.find_by(folder: parent, name: "Untitled document.txt")).to be_nil
  end

  scenario "uploads over the quota when the quota is disabled" do
    stub_const("STORAGE_QUOTA_LIMIT_BYTES", 1_000)
    stub_const("STORAGE_QUOTA_ENABLED", false)
    parent = Folder.create!(company: company, name: "Uncapped-#{SecureRandom.hex(3)}")
    seeded = attach_png(parent.stored_files.build(company: company, name: "seeded.png"))
    seeded.save!
    seeded.update_column(:file_size, 999)

    visit company_folder_path(company, parent)
    expect(page).to have_content(parent.name, wait: 10)

    attach_file "file", Rails.root.join("faker/files/Untitled document.txt")

    expect(page).to have_content("Untitled document.txt", wait: 10)
    expect(StoredFile.find_by(folder: parent, name: "Untitled document.txt")).to be_present
  end

  scenario "folder panel fills the remaining page area" do
    parent = Folder.create!(company: company, name: "Filler-#{SecureRandom.hex(3)}")

    visit company_folder_path(company, parent)
    expect(page).to have_selector("[data-storage-panel]", wait: 10)

    metrics = panel_metrics
    expect(metrics["found"]).to be true
    expect(metrics["widthCoverage"]).to be > 0.9
    expect(metrics["wrapperBottomGap"]).to be <= 40
    expect(metrics["panelBottomGap"]).to be <= 24
  end
end
