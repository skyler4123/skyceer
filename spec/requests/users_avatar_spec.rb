require "rails_helper"

RSpec.describe "Users avatar (PATCH /users/update_avatar)", type: :request do
  let(:user) { create(:user) }
  let(:employee) { create(:employee, user: user) }
  let(:jpeg_path) { Rails.root.join("faker/images/randoms/685-200x200.jpg").to_s }

  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
    ActionController::Base.allow_forgery_protection = original
  end

  before do
    get sign_in_for_test_path(email: user.email)
  end

  it "attaches the avatar to the user's first employee and returns the processed url" do
    employee
    patch update_avatar_users_path, params: {
      user: { avatar: Rack::Test::UploadedFile.new(jpeg_path, "image/jpeg") }
    }

    expect(response).to have_http_status(:ok)
    body = JSON.parse(response.body)
    expect(body["url"]).to include("/rails/active_storage/")
    expect(body["message"]).to eq("Avatar updated!")
    avatar = employee.reload.avatar
    expect(avatar).to be_present
    expect(avatar.attachable).to eq(employee)
    expect(avatar.attachment_name).to eq("avatar")
    expect(avatar.folder.name).to eq("avatar")
    expect(avatar.folder.parent.name).to eq("employees")
    expect(avatar.folder.parent.parent.name).to eq(STORAGE_SYSTEM_ROOT_NAME)
    expect(avatar.company).to eq(employee.company)
    expect(user.reload.avatar).to eq(body["url"])
  end

  it "replaces the previous avatar on a second upload" do
    employee
    patch update_avatar_users_path, params: {
      user: { avatar: Rack::Test::UploadedFile.new(jpeg_path, "image/jpeg") }
    }
    old_avatar_id = employee.reload.avatar.id

    patch update_avatar_users_path, params: {
      user: { avatar: Rack::Test::UploadedFile.new(jpeg_path, "image/jpeg") }
    }

    expect(response).to have_http_status(:ok)
    expect(employee.reload.avatar.id).not_to eq(old_avatar_id)
    expect(StoredFile.exists?(old_avatar_id)).to be false
  end

  it "rejects an oversized file with an errors array and attaches nothing" do
    employee
    file = Tempfile.new([ "oversized_avatar", ".jpg" ])
    file.write("a" * 600.kilobytes)
    file.rewind

    patch update_avatar_users_path, params: {
      user: { avatar: Rack::Test::UploadedFile.new(file.path, "image/jpeg") }
    }

    expect(response).to have_http_status(:unprocessable_content)
    expect(JSON.parse(response.body)).to have_key("errors")
    expect(employee.reload.avatar).to be_nil
  ensure
    file&.close!
  end

  it "rejects a non JPEG/PNG file with an errors array and attaches nothing" do
    employee
    patch update_avatar_users_path, params: {
      user: {
        avatar: Rack::Test::UploadedFile.new(
          Rails.root.join("faker/files/Untitled document.txt").to_s,
          "text/plain"
        )
      }
    }

    expect(response).to have_http_status(:unprocessable_content)
    expect(JSON.parse(response.body)).to have_key("errors")
    expect(employee.reload.avatar).to be_nil
  end

  it "rejects a missing avatar param with an errors array" do
    employee
    patch update_avatar_users_path, params: { user: {} }

    expect(response).to have_http_status(:unprocessable_content)
    expect(JSON.parse(response.body)["errors"]).to include("Avatar is required")
    expect(employee.reload.avatar).to be_nil
  end

  it "rejects the upload when the user has no employee record" do
    patch update_avatar_users_path, params: {
      user: { avatar: Rack::Test::UploadedFile.new(jpeg_path, "image/jpeg") }
    }

    expect(response).to have_http_status(:unprocessable_content)
    expect(JSON.parse(response.body)["errors"]).to be_present
  end

  it "writes the avatar slot on the first kept employee for a multi-company user" do
    first_employee = create(:employee, user: user)
    other_company = create(:company)
    other_employee = create(:employee, user: user, company: other_company)
    other_employee.update_column(:created_at, 1.day.from_now)

    patch update_avatar_users_path, params: {
      user: { avatar: Rack::Test::UploadedFile.new(jpeg_path, "image/jpeg") }
    }

    expect(response).to have_http_status(:ok)
    expect(other_employee.reload.avatar).to be_nil
    expect(first_employee.reload.avatar).to be_present
    expect(first_employee.avatar.company).to eq(first_employee.company)
  end
end
