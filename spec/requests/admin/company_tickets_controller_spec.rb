# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin::CompanyTicketsController", type: :request do
  let(:company) { create(:company) }
  let(:owner_employee) { company.employees.find_by(business_type: "owner") }
  let(:admin) { create(:user, :admin) }
  let!(:system_record) { System.find_or_create_by!(code: "system_global") { |s| s.name = "Spec System" } }
  let!(:ticket) do
    CompanyTicket.create!(company: company, employee: owner_employee,
      name: "Printer is down", priority: :urgent)
  end

  before do
    allow(WEBSOCKET).to receive(:publish_event)
    get sign_in_for_test_path(email: admin.email)
  end

  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
    ActionController::Base.allow_forgery_protection = original
  end

  def xlsx_file
    Tempfile.new([ "report", ".xlsx" ]).tap do |file|
      file.binmode
      file.write("fake-xlsx-bytes")
      file.rewind
    end
  end

  describe "access control" do
    it "redirects non-admin users" do
      get sign_in_for_test_path(email: company.user.email)

      get admin_company_tickets_path, as: :json

      expect(response).to have_http_status(:redirect)
    end
  end

  describe "GET #index" do
    it "lists the cross-company pool with pagination and open count" do
      other_company = create(:company)
      other_employee = other_company.employees.find_by(business_type: "owner")
      CompanyTicket.create!(company: other_company, employee: other_employee, name: "Other co")

      get admin_company_tickets_path, as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["company_tickets"].size).to eq(2)
      expect(body).to have_key("pagination")
      expect(body["open_count"]).to eq(2)
    end

    it "filters unassigned tickets" do
      ticket.assign_to!(admin, actor: admin)

      get admin_company_tickets_path, params: { unassigned: "1" }, as: :json

      expect(JSON.parse(response.body)["company_tickets"]).to be_empty
    end
  end

  describe "GET #show" do
    it "returns the ticket with actor names on logs and forced-download attachments" do
      CompanyTicketComment.create_for!(ticket: ticket,
        employee: owner_employee, message: "with file",
        files: [ { io: StringIO.new("fake-xlsx"), filename: "a.xlsx",
          content_type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" } ])

      get admin_company_ticket_path(ticket), as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)["company_ticket"]
      expect(body["logs"].first["actor_name"]).to be_present
      expect(body["logs"].first["actor_type"]).to eq("Employee")
      expect(body["comments"].first["attachments"].first["url"]).to include("disposition=attachment")
    end

    it "serves ticket-level and comment image attachments as display representations" do
      attach_slot(ticket, :files,
        upload_hash(png_bytes, filename: "ticket.png", content_type: "image/png"))
      CompanyTicketComment.create_for!(ticket: ticket, employee: owner_employee, message: "comment shot",
        files: [ { io: StringIO.new(png_bytes), filename: "comment.png", content_type: "image/png" } ])

      get admin_company_ticket_path(ticket), as: :json

      body = JSON.parse(response.body)["company_ticket"]
      expect(body["attachments"].first["image"]).to be(true)
      expect(body["attachments"].first["url"]).to include("/rails/active_storage/representations/")
      expect(body["comments"].first["attachments"].first["url"]).to include("/rails/active_storage/representations/")
    end
  end

  describe "POST #assign" do
    it "assigns the ticket to the current admin and publishes" do
      post assign_admin_company_ticket_path(ticket), as: :json

      expect(response).to have_http_status(:ok)
      expect(ticket.reload.assigned_user).to eq(admin)
      expect(WEBSOCKET).to have_received(:publish_event).with(
        channel: WEBSOCKET.channel_name(:company, company.id),
        event_key: :company_ticket_status_changed,
        data: { id: ticket.id }
      )
    end

    it "rejects a second admin taking the ticket with 422" do
      ticket.assign_to!(admin, actor: admin)
      other_admin = create(:user, :admin, email: SYSTEM_ADMIN_EMAILS.second)
      get sign_in_for_test_path(email: other_admin.email)

      post assign_admin_company_ticket_path(ticket), as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)).to have_key("errors")
    end
  end

  describe "POST #comment" do
    it "stamps first_responded_at and publishes" do
      post comment_admin_company_ticket_path(ticket), params: {
        company_ticket_comment: { message: "On it" }
      }, as: :json

      expect(response).to have_http_status(:created)
      expect(ticket.reload.first_responded_at).to be_present
      expect(WEBSOCKET).to have_received(:publish_event).with(
        channel: WEBSOCKET.channel_name(:company, company.id),
        event_key: :company_ticket_commented,
        data: { id: ticket.id }
      )
      body = JSON.parse(response.body)["company_ticket_comment"]
      expect(body["message"]).to eq("On it")
      expect(body["author_system"]).to eq(true)
      expect(body["employee_id"]).to be_present
      expect(body).to have_key("author_name")
      expect(body).to have_key("created_at")
      expect(body["attachments"]).to eq([])
    end

    it "routes an excel upload to file and exposes it in the payload" do
      post comment_admin_company_ticket_path(ticket), params: {
        company_ticket_comment: {
          message: "sheet",
          files: [ Rack::Test::UploadedFile.new(xlsx_file,
            "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet") ]
        }
      }

      expect(response).to have_http_status(:created)
      comment = CompanyTicketComment.last
      expect(comment.reload.file).to be_present
      expect(comment.image).to be_nil
      attachments = JSON.parse(response.body)["company_ticket_comment"]["attachments"]
      expect(attachments.size).to eq(1)
      expect(attachments.first["image"]).to be(false)
    end

    it "routes an image upload to image and serves its display variant" do
      post comment_admin_company_ticket_path(ticket), params: {
        company_ticket_comment: {
          message: "shot",
          files: [ Rack::Test::UploadedFile.new(
            Rails.root.join("faker/images/randoms/580-200x300.jpg"), "image/jpeg") ]
        }
      }

      expect(response).to have_http_status(:created)
      comment = CompanyTicketComment.last
      expect(comment.reload.image).to be_present
      expect(comment.file).to be_nil
      attachment = JSON.parse(response.body)["company_ticket_comment"]["attachments"].first
      expect(attachment["image"]).to be(true)
      expect(attachment["url"]).to include("/rails/active_storage/representations/")
    end

    it "rejects an image plus a file with 422 errors" do
      post comment_admin_company_ticket_path(ticket), params: {
        company_ticket_comment: {
          message: "both",
          files: [
            Rack::Test::UploadedFile.new(
              Rails.root.join("faker/images/randoms/580-200x300.jpg"), "image/jpeg"),
            Rack::Test::UploadedFile.new(xlsx_file,
              "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")
          ]
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)).to have_key("errors")
    end
  end

  describe "POST #resolve / #reopen" do
    it "resolves (stamps resolved_at) and reopens (clears it)" do
      ticket.assign_to!(admin, actor: admin)

      post resolve_admin_company_ticket_path(ticket), as: :json
      expect(ticket.reload).to be_status_resolved
      expect(ticket.resolved_at).to be_present

      post reopen_admin_company_ticket_path(ticket), as: :json
      expect(ticket.reload).to be_status_open
      expect(ticket.resolved_at).to be_nil
    end
  end
end
