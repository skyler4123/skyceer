# config/initializers/omniauth.rb

Rails.application.config.middleware.use OmniAuth::Builder do
  provider :google_oauth2,
           GOOGLE_CLIENT_ID,
           GOOGLE_CLIENT_SECRET,
           scope: "email,profile",
           prompt: "select_account",
           image_aspect_ratio: "square"
end

# Test Mode only in the test environment: development and production use the
# real Google provider (GOOGLE_CLIENT_ID/SECRET credentials).
if Rails.env.test?
  OmniAuth.config.test_mode = true

  OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new({
    provider: "google_oauth2",
    uid: "google-mock-123456789",
    info: {
      email: MOCK_OAUTH_EMAIL,
      name: "Manager One",
      first_name: "Manager",
      last_name: "One",
      image: "https://avatar.iran.liara.run/public/30"
    }
  })
end
