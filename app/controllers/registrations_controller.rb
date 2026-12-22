# app/controllers/registrations_controller.rb
# Serves Stimulus: registrations--new (sign-up page renders its form client-side)
# Endpoints: GET /sign_up (new) — Shell-First shell; POST /sign_up (create)

class RegistrationsController < ApplicationController
  REGISTRATION_RATE_LIMIT_MAX = 3
  REGISTRATION_RATE_LIMIT_WINDOW = 1.minute

  rate_limit to: REGISTRATION_RATE_LIMIT_MAX, within: REGISTRATION_RATE_LIMIT_WINDOW, only: :create

  skip_before_action :authenticate

  before_action :redirect_if_signed_in, only: :new

  def new
    stash_referral_code!
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json { render json: {} }
    end
  end

  def create
    unless policy_acceptances_given?
      redirect_to sign_up_path, alert: "Please accept the Terms of Service and Privacy Policy to create your account." and return
    end

    @user = User.new(user_params)
    created = false
    @user.transaction do
      if @user.save
        ConsentRecord.record_signup_acceptances!(
          @user, locale: I18n.locale.to_s, source: "web",
          marketing: params[:marketing_consent].to_s == "1"
        )
        redeem_submitted_referral_code!(@user)
        created = true
      end
    end

    if created
      session_record = @user.sessions.create!
      cookies.signed.permanent[:session_token] = { value: session_record.id, httponly: true }
      update_cookie(session: session_record, user: @user)

      send_email_verification
      redirect_to root_path, notice: "Welcome! You have signed up successfully"
    else
      redirect_to sign_up_path, alert: @user.errors.full_messages.to_sentence
    end
  end

  private
    # A visit carrying ?ref=CODE stashes the code for the Google path
    # (which has no form to submit it in). A visit without ref clears any
    # stash — removing ref from the URL is the opt-out, so it must also
    # free the Google button.
    def stash_referral_code!
      if params[:ref].present?
        cookies[SYSTEM_REFERRAL_STASH_COOKIE] = {
          value: params[:ref].to_s.strip.upcase,
          expires: SYSTEM_REFERRAL_STASH_EXPIRY, httponly: true
        }
      else
        cookies.delete(SYSTEM_REFERRAL_STASH_COOKIE)
      end
    end

    # The email form decides by what it submits: a code present in the
    # submission is always redeemed (locked read-only when it came from
    # the URL); absent means free. Invalid codes never block sign-up —
    # the user simply stays unredeemed and may paste a code later.
    def redeem_submitted_referral_code!(user)
      cookies.delete(SYSTEM_REFERRAL_STASH_COOKIE)
      code = params[:referral_code].to_s.strip
      return if code.blank?

      result = SystemReferrals::RedeemService.call(code: code, referred_user: user)
      Rails.logger.warn("[SystemReferrals] signup redeem failed: #{result[:errors]&.join(', ')}") unless result[:success]
    rescue StandardError => e
      Rails.logger.warn("[SystemReferrals] signup redeem failed: #{e.message}")
    end

    def policy_acceptances_given?
      params[:terms_accepted].to_s == "1" && params[:privacy_accepted].to_s == "1"
    end
    def redirect_if_signed_in
      redirect_to root_path if is_signed_in?
    end

    def user_params
      params.permit(:email, :password, :password_confirmation)
    end

    def send_email_verification
      UserMailer.with(user: @user).email_verification.deliver_later
    end
end
