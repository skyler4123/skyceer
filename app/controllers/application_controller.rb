class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Core authentication for all controllers
  include ApplicationController::AuthenticationConcern

  # Provides single-session protection methods (opt-in only)
  include ApplicationController::SingleSessionAccessConcern

  # Cookie management helpers
  include ApplicationController::CookieConcern

  include Pagy::Method

  # Universal filters
  before_action :set_current_request_details
  before_action :set_current_session
  before_action :authenticate
  # We only sync client_cache when user signed in that require current_user
  before_action :sync_client_cache_version, if: :current_user
  before_action :set_paper_trail_whodunnit
  around_action :switch_locale_from_cookie

  # --------------------------------------------------------------------------
  # SINGLE-SESSION MODE
  #
  # To restrict a controller (or specific actions) to ONLY ONE active device
  # at a time (e.g., banking, payments, sensitive settings), add this line:
  #
  #   before_action :enable_single_session_access
  #
  # Examples:
  #
  #   class BankingController < ApplicationController
  #     before_action :enable_single_session_access
  #   end
  #
  #   class PaymentsController < ApplicationController
  #     before_action :enable_single_session_access, only: [:new, :create, :confirm]
  #   end
  #
  # This keeps normal pages fully multi-device compatible.
  # --------------------------------------------------------------------------

  private

  # The browser mirrors its explicit language choice into the language_code
  # cookie (language_helpers.js). Every request resolves its locale from that
  # cookie so server-rendered copy (flashes, <html lang>) matches the client
  # dictionary. The homepage opts out: / vs /vi must stay URL-driven for SEO.
  def switch_locale_from_cookie(&action)
    locale = cookies[:language_code].to_s.to_sym
    locale = DEFAULT_LOCALE unless PUBLISHED_LOCALES.include?(locale)

    I18n.with_locale(locale, &action)
  end

  # The homepage in the active language. Requests pick their locale from the
  # language_code cookie, while the homepage picks it from the URL, so a flash
  # must land on the matching homepage to render in the same language.
  def home_path_for_locale
    I18n.locale == DEFAULT_LOCALE ? root_path : localized_home_path(locale: I18n.locale)
  end
end
