# frozen_string_literal: true

# Mobile::SessionsController — Shell-First sign-in page. The form submits
# natively (data-turbo="false") so the post-login redirect URL stays visible to
# the Hotwire Native shell, which reads the company id from it. Invalid
# credentials re-render the same shell with data-errors/data-values.
# Serves Stimulus: Mobile_Sessions_NewController
# Endpoints: GET /mobile/sign_in(.json), POST /mobile/sign_in, DELETE /mobile/sign_out
# Docs: docs/MOBILE.md §2-§4
class Mobile::SessionsController < Mobile::BaseController
  skip_before_action :authenticate, only: [ :new, :create ]

  def new
    if is_signed_in? && current_user
      employee = mobile_employee_for(current_user)
      return redirect_to mobile_company_home_path(employee.company) if employee
    end

    respond_to do |format|
      format.html do
        @page_title = "Sign in · #{SYSTEM_NAME}"
        render_mobile_shell(json_url: mobile_sign_in_path(format: :json))
      end
      format.json { render json: { email: nil } }
    end
  end

  def create
    @email = params[:email]
    user = User.authenticate_by(email: params[:email], password: params[:password])

    return render_invalid_credentials unless user

    if user.scheduled_for_deletion?
      return render_sign_in_failure("This account is scheduled for deletion. Check your email for the restore link to restore it.")
    end

    employee = mobile_employee_for(user)
    return render_missing_employee_profile unless employee

    session_record = user.sessions.create!(single_access_token: SecureRandom.hex(20))
    user.update!(single_access_token: session_record.single_access_token)
    update_cookie(session: session_record, user: user)
    session[:mobile_company_id] = employee.company_id
    redirect_to mobile_company_home_path(employee.company), notice: "Signed in"
  end

  def destroy
    current_session&.destroy
    session.delete(:mobile_company_id)
    session.delete(:mobile_payroll_unlock_company_id)
    session.delete(:mobile_payroll_unlock_expires_at)
    cookies.clear
    redirect_to mobile_sign_in_path, notice: "Signed out"
  end

  private

  def render_invalid_credentials
    render_sign_in_failure("Invalid email or password")
  end

  def render_missing_employee_profile
    render_sign_in_failure("No employee profile is linked to this account.")
  end

  def render_sign_in_failure(message)
    respond_to do |format|
      format.html do
        @page_title = "Sign in · #{SYSTEM_NAME}"
        render_mobile_shell(
          json_url: mobile_sign_in_path(format: :json),
          action: "new",
          status: :unprocessable_content,
          data: {
            errors: [ message ].to_json,
            values: { email: @email }.to_json
          }
        )
      end
      format.any { head :unprocessable_content }
    end
  end

  def mobile_employee_for(user)
    employees = user.employees.includes(:company)
    employees.find_by(company_id: session[:mobile_company_id]) || employees.first
  end
end
