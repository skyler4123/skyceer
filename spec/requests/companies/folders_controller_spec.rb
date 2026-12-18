# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Companies::FoldersController", type: :request do
  let(:company) { create(:company) }

  before do
    get sign_in_for_test_path(email: company.user.email)
  end

  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
    ActionController::Base.allow_forgery_protection = original
  end

  describe "GET #index" do
    it "lists root folders as buckets" do
      root = Folder.create!(company: company, name: "Bucket-A")
      Folder.create!(company: company, name: "Bucket-B")

      get "/companies/#{company.id}/folders.json"

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["folders"].map { |f| f["id"] }).to include(root.id)
    end

    it "lists children when parent_id given" do
      parent = Folder.create!(company: company, name: "Bucket-A")
      child = Folder.create!(company: company, name: "Child", parent: parent)

      get "/companies/#{company.id}/folders.json", params: { parent_id: parent.id }

      expect(response).to have_http_status(:ok)
      ids = JSON.parse(response.body)["folders"].map { |f| f["id"] }
      expect(ids).to contain_exactly(child.id)
    end

    it "excludes system-managed folders from root buckets" do
      employee = create(:employee, company: company)
      attach_slot(employee, :avatar,
        upload_hash(File.binread(Rails.root.join("faker/images/randoms/685-200x200.jpg")),
          filename: "avatar.jpg", content_type: "image/jpeg"), replace: true)
      visible = Folder.create!(company: company, name: "Bucket-Visible")

      get "/companies/#{company.id}/folders.json"

      expect(response).to have_http_status(:ok)
      ids = JSON.parse(response.body)["folders"].map { |f| f["id"] }
      expect(ids).to eq([ visible.id ])
    end

    it "returns 404 errors when parent_id points at a system folder" do
      employee = create(:employee, company: company)
      attach_slot(employee, :avatar,
        upload_hash(File.binread(Rails.root.join("faker/images/randoms/685-200x200.jpg")),
          filename: "avatar.jpg", content_type: "image/jpeg"), replace: true)
      system_root = Folder.find_by!(company: company, name: STORAGE_SYSTEM_ROOT_NAME, parent_id: nil)

      get "/companies/#{company.id}/folders.json", params: { parent_id: system_root.id }

      expect(response).to have_http_status(:not_found)
      expect(JSON.parse(response.body)).to have_key("errors")
    end
  end

  describe "GET #show" do
    it "returns folder with subfolders files and breadcrumbs" do
      parent = Folder.create!(company: company, name: "Bucket-A")
      child = Folder.create!(company: company, name: "Child", parent: parent)
      sf = parent.stored_files.build(company: company, name: "doc.pdf")
      sf.file.attach(io: StringIO.new("pdfdata"), filename: "doc.pdf", content_type: "application/pdf")
      sf.save!

      get "/companies/#{company.id}/folders/#{parent.id}.json"

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["folder"]["id"]).to eq(parent.id)
      expect(body["subfolders"].map { |f| f["id"] }).to contain_exactly(child.id)
      expect(body["files"].map { |f| f["id"] }).to contain_exactly(sf.id)
      expect(body["breadcrumbs"].map { |b| b["id"] }).to include(parent.id)
    end

    it "returns 404 errors for foreign folder" do
      other = create(:company)
      foreign = Folder.create!(company: other, name: "Foreign")

      get "/companies/#{company.id}/folders/#{foreign.id}.json"

      expect(response).to have_http_status(:not_found)
      expect(JSON.parse(response.body)).to have_key("errors")
    end

    it "returns 404 errors for a system-managed folder" do
      employee = create(:employee, company: company)
      attach_slot(employee, :avatar,
        upload_hash(File.binread(Rails.root.join("faker/images/randoms/685-200x200.jpg")),
          filename: "avatar.jpg", content_type: "image/jpeg"), replace: true)
      system_root = Folder.find_by!(company: company, name: STORAGE_SYSTEM_ROOT_NAME, parent_id: nil)

      get "/companies/#{company.id}/folders/#{system_root.id}.json"

      expect(response).to have_http_status(:not_found)
      expect(JSON.parse(response.body)["errors"]).to be_present
    end

    it "marks image files with a thumbnail URL and category" do
      parent = Folder.create!(company: company, name: "Bucket-Img")
      image = attach_png(parent.stored_files.build(company: company, name: "photo.png"))
      image.save!
      text = parent.stored_files.build(company: company, name: "notes.txt")
      text.file.attach(io: StringIO.new("hello"), filename: "notes.txt", content_type: "text/plain")
      text.save!

      get "/companies/#{company.id}/folders/#{parent.id}.json"

      body = JSON.parse(response.body)
      image_json = body["files"].find { |f| f["id"] == image.id }
      text_json = body["files"].find { |f| f["id"] == text.id }
      expect(image_json["file_category"]).to eq("image")
      expect(image_json["thumb_url"]).to include("/rails/active_storage/representations/")
      expect(image_json["preview_url"]).to include("/rails/active_storage/representations/")
      expect(image_json["updated_at"]).to be_present
      expect(text_json["file_category"]).to eq("text")
      expect(text_json["thumb_url"]).to be_nil
      expect(text_json["preview_url"]).to be_nil
    end

    it "paginates files at STORAGE_FILES_PER_PAGE and keeps subfolders complete" do
      parent = Folder.create!(company: company, name: "Bucket-Many")
      Folder.create!(company: company, name: "Child", parent: parent)
      (STORAGE_FILES_PER_PAGE + 1).times do |i|
        sf = parent.stored_files.build(company: company, name: format("file-%02d.txt", i + 1))
        sf.file.attach(io: StringIO.new("data"), filename: sf.name, content_type: "text/plain")
        sf.save!
      end

      get "/companies/#{company.id}/folders/#{parent.id}.json"

      body = JSON.parse(response.body)
      expect(body["files"].length).to eq(STORAGE_FILES_PER_PAGE)
      expect(body["subfolders"].length).to eq(1)
      expect(body["pagination"]["page"]).to eq(1)
      expect(body["pagination"]["last"]).to eq(2)
      expect(body["pagination"]["count"]).to eq(STORAGE_FILES_PER_PAGE + 1)

      get "/companies/#{company.id}/folders/#{parent.id}.json", params: { page: 2 }

      expect(JSON.parse(response.body)["files"].length).to eq(1)
    end

    it "returns pagination for a folder with no files" do
      parent = Folder.create!(company: company, name: "Bucket-Empty")

      get "/companies/#{company.id}/folders/#{parent.id}.json"

      expect(JSON.parse(response.body)["pagination"]).to include("page" => 1, "last" => 1, "count" => 0)
    end

    it "falls back to page 1 for a non-numeric page param" do
      parent = Folder.create!(company: company, name: "Bucket-Junk")

      get "/companies/#{company.id}/folders/#{parent.id}.json", params: { page: "abc" }

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["pagination"]["page"]).to eq(1)
    end
  end

  describe "POST #create" do
    it "creates a root bucket" do
      expect {
        post "/companies/#{company.id}/folders.json", params: { folder: { name: "Bucket-A" } }, as: :json
      }.to change(Folder, :count).by(1)

      expect(response).to have_http_status(:created)
      expect(JSON.parse(response.body)["folder"]["name"]).to eq("Bucket-A")
    end

    it "returns 422 errors for duplicate name" do
      Folder.create!(company: company, name: "Bucket-A")

      post "/companies/#{company.id}/folders.json", params: { folder: { name: "Bucket-A" } }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)).to have_key("errors")
    end

    it "returns 422 errors when folder param is missing" do
      post "/companies/#{company.id}/folders.json", params: {}, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)).to have_key("errors")
    end
  end

  describe "DELETE #destroy" do
    it "destroys an empty folder" do
      folder = Folder.create!(company: company, name: "Bucket-A")

      expect {
        delete "/companies/#{company.id}/folders/#{folder.id}.json"
      }.to change(Folder, :count).by(-1)

      expect(response).to have_http_status(:ok)
    end

    it "blocks destroy when folder is not empty" do
      parent = Folder.create!(company: company, name: "Bucket-A")
      Folder.create!(company: company, name: "Child", parent: parent)

      delete "/companies/#{company.id}/folders/#{parent.id}.json"

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)).to have_key("errors")
      expect(Folder.exists?(parent.id)).to be true
    end

    it "returns 404 errors for foreign folder destroy" do
      other = create(:company)
      foreign = Folder.create!(company: other, name: "Foreign")

      expect {
        delete "/companies/#{company.id}/folders/#{foreign.id}.json"
      }.not_to change(Folder, :count)

      expect(response).to have_http_status(:not_found)
      expect(JSON.parse(response.body)).to have_key("errors")
    end

    it "returns 404 errors for a system folder destroy" do
      employee = create(:employee, company: company)
      attach_slot(employee, :avatar,
        upload_hash(File.binread(Rails.root.join("faker/images/randoms/685-200x200.jpg")),
          filename: "avatar.jpg", content_type: "image/jpeg"), replace: true)
      system_root = Folder.find_by!(company: company, name: STORAGE_SYSTEM_ROOT_NAME, parent_id: nil)

      delete "/companies/#{company.id}/folders/#{system_root.id}.json"

      expect(response).to have_http_status(:not_found)
      expect(Folder.exists?(system_root.id)).to be true
    end
  end

  describe "PATCH #update" do
    it "returns 422 errors for descendant parent cycle" do
      parent = Folder.create!(company: company, name: "Parent")
      child = Folder.create!(company: company, name: "Child", parent: parent)

      patch "/companies/#{company.id}/folders/#{parent.id}.json",
        params: { folder: { parent_id: child.id } }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)).to have_key("errors")
    end
  end
end
