module SessionsController::OmniauthConcern
  extend ActiveSupport::Concern
  include ReferralStashConcern

  included do
    # 1. Register the method as an official callback filter first!
    before_action :concern_skip_before_action

    # 2. Now that Rails knows it exists, you can safely skip it for OmniAuth routes
    # Skip CSRF check only if you trust OmniAuth middleware's internal protection
    # skip_before_action :verify_authenticity_token, only: :create_from_omniauth
    skip_before_action :concern_skip_before_action, only: %i[ new create_from_omniauth auth_failure create sign_out sign_in_for_test ]
  end

  # POST/GET /auth/:provider/callback
  def create_from_omniauth
    auth_data = request.env["omniauth.auth"]
    existed_before = User.exists?(provider: auth_data.provider, uid: auth_data.uid) ||
                     User.exists?(email: auth_data.info.email)
    user = User.from_omniauth(auth_data)
    consume_system_referral_stash!(user, newly_created: !existed_before) if user.persisted?

    if user.persisted? && user.scheduled_for_deletion?
      redirect_to sign_in_path, alert: "This account is scheduled for deletion. Check your email for the restore link to restore it."
    elsif user.persisted?
      # The sign-in/sign-up pages show the Google notice ("By continuing with
      # Google you agree to the Terms and Privacy Policy"), so record the
      # required acceptances idempotently — covers Google-only sign-ups and
      # pre-policy accounts signing in with Google for the first time.
      ConsentRecord.record_signup_acceptances!(user, locale: I18n.locale.to_s, source: "google_oauth")

      # 1. Mirror your exact session token generation architecture
      @session = user.sessions.create!(single_access_token: SecureRandom.hex(20))
      user.update!(single_access_token: @session.single_access_token)

      # 2. Fire your CookieConcern logic to handle auth state and cache syncing
      update_cookie(
        session: @session,
        user: user
      )

      redirect_to root_path, notice: "Signed in successfully with Google"
    else
      # If validations fail, send them back to sign-in with structural context
      redirect_to sign_in_path, alert: "Could not sign you in: #{user.errors.full_messages.to_sentence}"
    end
  end

  # GET /auth/failure
  def auth_failure
    redirect_to sign_in_path, alert: "Google authentication failed or was cancelled."
  end

  def concern_skip_before_action
    authenticate
  end
end
