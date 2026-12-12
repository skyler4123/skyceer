# app/controllers/privacy_centers_controller.rb
# Serves Stimulus: privacy_centers--show (Privacy Center page),
#                  privacy_centers--delete-account (delete account page),
#                  privacy_centers--restore-account (restore page)
# Endpoints: GET /privacy_center (show) — Shell-First shell + JSON state;
#            PATCH /privacy_center (update) — record policy acceptances and
#            marketing grant/withdraw events for the signed-in user;
#            GET /privacy_center/delete_account (delete_account) — eligibility
#            + linked companies for the signed-in user;
#            DELETE /privacy_center/delete_account (destroy_account) — schedule
#            a normal user's account purge via Users::AccountErasureService;
#            GET /privacy_center/restore_account (restore_account) — emailed
#            restore-link state (no auth); POST same path
#            (restore_account_perform) — cancel the purge (no auth).

class PrivacyCentersController < ApplicationController
  # The restore link is emailed precisely because the account is locked out;
  # these actions must work without a session.
  skip_before_action :authenticate, only: %i[ restore_account restore_account_perform ]

  def show
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json { render json: consent_state }
    end
  end

  def update
    if truthy?(params[:accept_policies])
      ConsentRecord.record_signup_acceptances!(current_user, locale: I18n.locale.to_s, source: "web")
    end
    update_marketing_preference if params.key?(:marketing_consent)

    render json: consent_state.merge(success: true, message: "Preferences saved")
  rescue ActiveRecord::RecordInvalid => e
    render json: { errors: e.record.errors.full_messages }, status: :unprocessable_content
  end

  def delete_account
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json { render json: delete_account_state }
    end
  end

  def destroy_account
    confirmation = params.require(:account_erasure).permit(:email, :acknowledge)
    errors = confirmation_errors(confirmation)
    return render json: { errors: errors }, status: :unprocessable_content if errors.any?

    eligibility = Users::AccountErasureService.eligibility(user: current_user)
    unless eligibility[:eligible]
      message = Users::AccountErasureService::REASON_MESSAGES.fetch(eligibility[:reason])
      return render json: { errors: [ message ] }, status: :unprocessable_content
    end

    begin
      purge = Users::AccountErasureService.schedule(user: current_user)
    rescue Users::AccountErasureService::Error => e
      return render json: { errors: [ e.message ] }, status: :unprocessable_content
    end

    render json: {
      success: true,
      message: "Your Skyceer account deletion is scheduled for #{purge.purge_at.iso8601}. We emailed you a restore link — restore within #{purge.grace_period_days} days or your account will be permanently deleted. Your employee and customer records remain with your company."
    }
  rescue ActionController::ParameterMissing => e
    render json: { errors: [ e.message ] }, status: :unprocessable_content
  end

  def restore_account
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json { render json: restore_account_state }
    end
  end

  def restore_account_perform
    purge = PurgeUser.find_by_token_for(:account_restore, params[:token].to_s)

    begin
      Users::AccountErasureService.restore(purge_user: purge)
    rescue Users::AccountErasureService::Error => e
      return render json: { errors: [ e.message ] }, status: :unprocessable_content
    end

    render json: {
      success: true,
      message: "Your Skyceer account has been restored. You can sign in again."
    }
  end

  private
    def truthy?(value)
      %w[1 true].include?(value.to_s)
    end

    def update_marketing_preference
      desired = truthy?(params[:marketing_consent])
      return if desired == ConsentRecord.granted?(current_user, "marketing")

      ConsentRecord.record!(
        user: current_user, policy_key: "marketing",
        action: desired ? :granted : :withdrawn,
        locale: I18n.locale.to_s, source: "web"
      )
    end

    def consent_state
      {
        privacy_version: PRIVACY_POLICY_VERSION,
        terms_version: TERMS_POLICY_VERSION,
        grace_period_days: ACCOUNT_DELETION_GRACE_DAYS,
        pending_reacceptance: ConsentRecord.pending_reacceptance?(current_user),
        consents: {
          privacy_policy: policy_status("privacy_policy"),
          terms_of_service: policy_status("terms_of_service"),
          marketing: policy_status("marketing")
        }
      }
    end

    def delete_account_state
      eligibility = Users::AccountErasureService.eligibility(user: current_user)

      {
        eligible: eligibility[:eligible],
        reason: eligibility[:reason]&.to_s,
        email: current_user.email,
        grace_period_days: ACCOUNT_DELETION_GRACE_DAYS,
        scheduled_purge_at: ACCOUNT_DELETION_GRACE_DAYS.days.from_now.iso8601,
        linked_companies: linked_companies
      }
    end

    def restore_account_state
      purge = PurgeUser.find_by_token_for(:account_restore, params[:token].to_s)
      return { valid: false, reason: "invalid_or_expired", grace_period_days: ACCOUNT_DELETION_GRACE_DAYS } unless purge

      base = { purge_at: purge.purge_at&.iso8601, grace_period_days: purge.grace_period_days }
      return base.merge(valid: false, reason: "not_restorable") unless purge.status_pending?
      return base.merge(valid: false, reason: "expired") unless purge.purge_at.future?

      base.merge(valid: true, reason: nil)
    end

    # Companies where this user's weakly linked person records remain after
    # deletion — named on the page so the user sees exactly which company's
    # responsibility their employee/customer record stays with.
    def linked_companies
      kinds_by_company = Hash.new { |hash, key| hash[key] = [] }
      Employee.where(user_id: current_user.id).find_each { |e| kinds_by_company[e.company_id] |= [ "employee" ] }
      Customer.where(user_id: current_user.id).find_each { |c| kinds_by_company[c.company_id] |= [ "customer" ] }

      Company.where(id: kinds_by_company.keys).map do |company|
        { company_id: company.id, name: company.name, kinds: kinds_by_company[company.id].sort }
      end
    end

    def confirmation_errors(confirmation)
      errors = []
      errors << "You must acknowledge what account deletion means before continuing." unless truthy?(confirmation[:acknowledge])
      unless confirmation[:email].to_s.strip.downcase == current_user.email.to_s.strip.downcase
        errors << "The email does not match your account email."
      end
      errors
    end

    def policy_status(policy_key)
      record = ConsentRecord.current_for(current_user, policy_key)
      return { accepted: false, granted: false } if record.blank?

      {
        accepted: record.action_accepted?,
        granted: record.action_granted?,
        version: record.policy_version,
        at: record.created_at
      }
    end
end
