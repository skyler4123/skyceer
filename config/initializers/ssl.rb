# config/initializers/ssl.rb
#
# Production SSL scheme, driven by ASSUME_SSL (config/initializers/constants.rb).
# This lives in an initializer rather than config/environments/production.rb
# because environment files are evaluated before the constants initializer
# loads. The middleware stack is built after user initializers, so setting
# force_ssl here still takes effect.
#
# ASSUME_SSL=true (the default) assumes TLS terminates at the reverse proxy
# (Traefik/Cloudflare) and forces HTTPS: URL scheme reconstruction, secure
# cookies, HSTS, and the CSRF Origin check all follow. ASSUME_SSL=false is a
# localhost-only escape hatch for exercising the production compose stack
# over plain http://localhost pre-release — never set it on skyceer.com.
if Rails.env.production?
  Rails.application.config.assume_ssl = ASSUME_SSL
  Rails.application.config.force_ssl = ASSUME_SSL
end
