# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Companies::EmployeesController login provisioning", type: :request, active_job: true do
  include ActiveJob::TestHelper
  include ActionMailer::TestHelper

  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
    ActionController::Base.allow_forgery_protection = original
  end

  let(:company) { create(:company) }
  let(:owner) { company.user }
  let(:base_params) do
    {
      employee: {
        name: "Hired Person",
        email: "hired@example.com",
        business_type: "full_time"
      }
    }
  end

  before do
    get sign_in_for_test_path(email: owner.email)
    ActionMailer::Base.deliveries.clear
  end

  describe "POST /companies/:company_id/employees" do
    it "creates an employee and an owner-provisioned login" do
      params = base_params.deep_merge(employee: { create_login: "1" })

      expect {
        post company_employees_path(company), params: params, as: :json
      }.to change(Employee, :count).by(1)
        .and change(User, :count).by(1)
        .and have_enqueued_mail(UserMailer, :invitation_instructions)

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      employee = Employee.find(body.dig("employee", "id"))
      expect(employee.user.email).to eq("hired@example.com")
      expect(body["message"]).to include("password setup email")
    end

    it "creates an employee without a login when the flag is omitted" do
      expect {
        post company_employees_path(company), params: base_params, as: :json
      }.to change(Employee, :count).by(1)
        .and change(User, :count).by(0)

      expect(response).to have_http_status(:created)
      expect(Employee.find_by(name: "Hired Person").user).to be_nil
    end

    it "rejects an email owned by another owner and rolls the employee back" do
      other_owner = create(:user, :company_owner)
      Seed::UserService.create(
        email: "hired@example.com",
        parent_user: other_owner,
        system_role: :company_employee
      )
      params = base_params.deep_merge(employee: { create_login: "1" })

      expect {
        post company_employees_path(company), params: params, as: :json
      }.not_to change(Employee, :count)

      expect(response).to have_http_status(:unprocessable_content)
      body = JSON.parse(response.body)
      expect(body["errors"]).to include(/another owner's account/)
    end

    it "rejects an unowned self-signup email and rolls the employee back" do
      Seed::UserService.create(
        email: "hired@example.com",
        system_role: :company_employee
      )
      params = base_params.deep_merge(employee: { create_login: "1" })

      expect {
        post company_employees_path(company), params: params, as: :json
      }.not_to change(Employee, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to include(/not managed by this owner/)
    end

    it "returns the canonical errors array for an invalid employee" do
      post company_employees_path(company), params: { employee: { name: "", business_type: "full_time" } }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      body = JSON.parse(response.body)
      expect(body["errors"]).to be_an(Array)
      expect(body).not_to have_key("error")
    end
  end

  describe "POST /companies/:company_id/employees/:id/provision_login" do
    let!(:employee) { Employee.create!(company: company, name: "Later Login", business_type: :full_time) }

    it "creates a login and sends the invitation" do
      expect {
        post provision_login_company_employee_path(company, employee),
          params: { email: "later@example.com" }, as: :json
      }.to change(User, :count).by(1)
        .and have_enqueued_mail(UserMailer, :invitation_instructions)

      expect(response).to have_http_status(:ok)
      expect(employee.reload.user.email).to eq("later@example.com")
      expect(JSON.parse(response.body)["message"]).to include("Invitation email sent")
    end

    it "rejects a blank email" do
      post provision_login_company_employee_path(company, employee), params: { email: "" }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to include(/Email is required/)
      expect(employee.reload.user).to be_nil
    end

    it "rejects an email owned by another owner" do
      other_owner = create(:user, :company_owner)
      Seed::UserService.create(
        email: "later@example.com",
        parent_user: other_owner,
        system_role: :company_employee
      )

      post provision_login_company_employee_path(company, employee),
        params: { email: "later@example.com" }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to include(/another owner's account/)
      expect(employee.reload.user).to be_nil
    end

    it "rejects an unowned self-signup account" do
      Seed::UserService.create(
        email: "later@example.com",
        system_role: :company_employee
      )

      post provision_login_company_employee_path(company, employee),
        params: { email: "later@example.com" }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to include(/not managed by this owner/)
      expect(employee.reload.user).to be_nil
    end

    it "rejects an employee that already has a login" do
      employee.update!(user: create(:user))

      post provision_login_company_employee_path(company, employee),
        params: { email: "another@example.com" }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to include(/already has a login/)
    end
  end

  describe "POST /companies/:company_id/employees/:id/resend_invitation" do
    it "resends the invitation for an existing login" do
      employee = create(:employee, company: company, name: "Has Login")

      expect {
        post resend_invitation_company_employee_path(company, employee), as: :json
      }.to have_enqueued_mail(UserMailer, :invitation_instructions)

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["message"]).to include("Invitation email sent")
    end

    it "rejects an employee without a login" do
      employee = Employee.create!(company: company, name: "No Login", business_type: :full_time)

      post resend_invitation_company_employee_path(company, employee), as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to include(/No login is linked/)
    end
  end

  describe "authorization" do
    it "forbids a non-owner from provisioning or resending" do
      employee = Employee.create!(company: company, name: "Target", business_type: :full_time)
      non_owner_user = create(:user)
      create(:employee, company: company, user: non_owner_user, name: "Non Owner")

      get sign_out_path
      get sign_in_for_test_path(email: non_owner_user.email)

      post provision_login_company_employee_path(company, employee),
        params: { email: "nope@example.com" }, as: :json
      expect(response).to have_http_status(:forbidden)

      post resend_invitation_company_employee_path(company, employee), as: :json
      expect(response).to have_http_status(:forbidden)
    end
  end
end
