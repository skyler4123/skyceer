# app/controllers/privacy_centers_controller.rb
# Serves Stimulus: privacy_centers--show (Privacy Center page)
# Endpoints: GET /privacy_center (show) — Shell-First shell + JSON state;
#            PATCH /privacy_center (update) — record policy acceptances and
#            marketing grant/withdraw events for the signed-in user.

class PrivacyCentersController < ApplicationController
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
        pending_reacceptance: ConsentRecord.pending_reacceptance?(current_user),
        consents: {
          privacy_policy: policy_status("privacy_policy"),
          terms_of_service: policy_status("terms_of_service"),
          marketing: policy_status("marketing")
        }
      }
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
