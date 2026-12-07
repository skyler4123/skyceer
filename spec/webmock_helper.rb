# frozen_string_literal: true

# Network stubbing for external services, scoped to examples tagged :webmock.
# We deliberately do NOT load webmock/rspec's global suite hook: it enables
# WebMock for every example, which would block real localhost HTTP used by
# Meilisearch and the mock API server. See docs/AI_PROVIDERS.md.
require "webmock"
require "webmock/rspec/matchers"

RSpec.configure do |config|
  config.include WebMock::API
  config.include WebMock::Matchers

  config.around(:each, :webmock) do |example|
    WebMock.enable!
    WebMock.disable_net_connect!(allow_localhost: true)
    example.run
  ensure
    WebMock.reset!
    WebMock.disable!
  end
end
