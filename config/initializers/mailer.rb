# config/initializers/mailer.rb
#
# Production transactional email goes through Resend over SMTP (username
# "resend", password = RESEND_API_KEY). Development keeps Mailpit and test
# keeps :test delivery (config/environments/*.rb), so the real from-address
# (MAIL_FROM_ADDRESS) renders everywhere without anything leaving the
# machine outside production. See docs/ENVIRONMENT.md and
# docs/EMAIL_PREVIEW.md.

if Rails.env.production?
  # Mail links must point at the canonical host, not the example.com
  # placeholder in config/environments/production.rb.
  Rails.application.config.action_mailer.default_url_options =
    { host: URI.parse(CANONICAL_BASE_URL).host }

  if RESEND_API_KEY.present?
    Rails.application.config.action_mailer.delivery_method = :smtp
    Rails.application.config.action_mailer.smtp_settings = {
      address: "smtp.resend.com",
      port: 587,
      user_name: "resend",
      password: RESEND_API_KEY,
      authentication: :plain,
      enable_starttls_auto: true
    }
  end
end
