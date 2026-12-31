# frozen_string_literal: true

require "rails_helper"
require "open3"

# Proves the environment-backed constants declared in
# config/initializers/constants.rb follow the documented precedence:
# ENV > Rails.application.credentials > hardcoded default.
# See docs/ENVIRONMENT.md.
RSpec.describe "Environment-backed constants" do
  CATALOG = %w[
    CANONICAL_BASE_URL
    MEILISEARCH_HOST MEILISEARCH_API_KEY
    CENTRIFUGO_API_KEY CENTRIFUGO_ENDPOINT CENTRIFUGO_TOKEN_HMAC_SECRET_KEY
    GOOGLE_CLIENT_ID GOOGLE_CLIENT_SECRET
    MOCK_QR_GATEWAY_URL MOCK_QR_WEBHOOK_URL
    MOCK_REDIRECT_GATEWAY_URL MOCK_REDIRECT_WEBHOOK_URL MOCK_API_PING_URL
    GEMINI_API_KEY GEMINI_API_BASE_URL
    AI_STREAM_URL AI_STREAM_TOKEN_SECRET AI_INTERNAL_SECRET
    WEBHOOK_BANK_PAYMENT_SECRET WEBHOOK_REDIRECT_PAYMENT_SECRET
    JOB_CONCURRENCY
    REDIS_URL_PRODUCTION REDIS_URL_DEVELOPMENT REDIS_URL_TEST
    RUSTFS_ACCESS_KEY_ID RUSTFS_SECRET_ACCESS_KEY RUSTFS_ENDPOINT_URL
    RUSTFS_PUBLIC_ENDPOINT_URL
    MISSION_CONTROL_USER MISSION_CONTROL_PASSWORD SMTP_ADDRESS
    RESEND_API_KEY MAIL_FROM_ADDRESS
    TEST_ENV_NUMBER
  ].freeze

  # Runs the code in a fresh Rails boot so the constant is resolved by the
  # initializer under the given ENV, not by the already-booted test process.
  def constant_from_runner(code, env = {})
    stdout, stderr, status = Open3.capture3(env, "bin/rails", "runner", code, chdir: Rails.root.to_s)
    raise "bin/rails runner failed:\n#{stderr}" unless status.success?

    stdout
  end

  describe "precedence" do
    it "prefers ENV over credentials and the default" do
      expect(
        constant_from_runner("print MEILISEARCH_HOST", "MEILISEARCH_HOST" => "http://env.test")
      ).to eq("http://env.test")
    end

    it "falls back to the default when ENV and credentials are unset" do
      # :mission_control_user is a new credential key, so it is absent from
      # the encrypted file in every environment.
      expect(
        constant_from_runner("print MISSION_CONTROL_USER", "MISSION_CONTROL_USER" => nil)
      ).to eq("dev")
    end

    it "uses the code default for keys deliberately absent from credentials" do
      # canonical_base_url / job_concurrency were removed from every
      # environment's credentials file (they duplicated these defaults);
      # an unset ENV must resolve to the default, not nil. See
      # docs/ENVIRONMENT.md §3.1.
      expect(
        constant_from_runner("print CANONICAL_BASE_URL", "CANONICAL_BASE_URL" => nil)
      ).to eq("https://skyceer.com")
      expect(
        constant_from_runner("print JOB_CONCURRENCY", "JOB_CONCURRENCY" => nil)
      ).to eq("1")
    end
  end

  describe "GEMINI_API_KEY" do
    # Credential-only (shared with GOOGLE_*): no coded default, so an
    # unset ENV falls back to the credential (nil when absent).
    it "falls back to the credential when ENV is unset" do
      expect(
        constant_from_runner(
          "print GEMINI_API_KEY",
          "GEMINI_API_KEY" => nil
        )
      ).to eq("test-gemini-key")
    end

    it "prefers ENV over the credential" do
      expect(
        constant_from_runner("print GEMINI_API_KEY", "GEMINI_API_KEY" => "env-key")
      ).to eq("env-key")
    end
  end

  describe "GOOGLE_CLIENT_ID" do
    # Same credential-only shape as GEMINI_API_KEY: no coded default, so an
    # unset ENV falls back to the credential.
    it "falls back to the credential when ENV is unset" do
      expect(
        constant_from_runner(
          "print GOOGLE_CLIENT_ID",
          "GOOGLE_CLIENT_ID" => nil
        )
      ).to eq("test-google-client-id")
    end

    it "prefers ENV over the credential" do
      expect(
        constant_from_runner("print GOOGLE_CLIENT_ID", "GOOGLE_CLIENT_ID" => "env-key")
      ).to eq("env-key")
    end
  end

  describe "RUSTFS_PUBLIC_ENDPOINT_URL" do
    it "prefers ENV over the credential and the default" do
      expect(
        constant_from_runner(
          "print RUSTFS_PUBLIC_ENDPOINT_URL",
          "RUSTFS_PUBLIC_ENDPOINT_URL" => "https://browser.test:9000"
        )
      ).to eq("https://browser.test:9000")
    end

    it "falls back to the test credential when ENV is unset (no coded default)" do
      expect(
        constant_from_runner(
          "print RUSTFS_PUBLIC_ENDPOINT_URL",
          "RUSTFS_PUBLIC_ENDPOINT_URL" => nil
        )
      ).to eq("http://storage:9000")
    end
  end

  describe "RESEND_API_KEY" do
    # Credential-only (production holds the real key; test credentials
    # carry resend_api_key empty), so an unset ENV resolves to nil and
    # test delivery stays :test — no real mail from the suite.
    it "resolves to nil when ENV is unset and the test credential is empty" do
      expect(
        constant_from_runner("print RESEND_API_KEY.inspect", "RESEND_API_KEY" => nil)
      ).to eq("nil")
    end

    it "prefers ENV over the credential" do
      expect(
        constant_from_runner("print RESEND_API_KEY", "RESEND_API_KEY" => "env-key")
      ).to eq("env-key")
    end
  end

  describe "MAIL_FROM_ADDRESS" do
    it "defaults to the system no-reply address when ENV and credential are unset" do
      expect(
        constant_from_runner("print MAIL_FROM_ADDRESS", "MAIL_FROM_ADDRESS" => nil)
      ).to eq("no-reply@skyceer.com")
    end

    it "prefers ENV over the default" do
      expect(
        constant_from_runner("print MAIL_FROM_ADDRESS", "MAIL_FROM_ADDRESS" => "mail@env.test")
      ).to eq("mail@env.test")
    end
  end

  describe "typed values" do
    it "coerces integer constants" do
      expect(
        constant_from_runner("print JOB_CONCURRENCY.class", "JOB_CONCURRENCY" => "7")
      ).to eq("Integer")
      expect(
        constant_from_runner("print JOB_CONCURRENCY", "JOB_CONCURRENCY" => "7")
      ).to eq("7")
    end

    it "keeps the parallel worker id from ENV so Redis and Meilisearch stay isolated" do
      expect(
        constant_from_runner("print TEST_ENV_NUMBER", "TEST_ENV_NUMBER" => "7")
      ).to eq("7")
    end

    it "hardcodes ASSUME_SSL to true regardless of ENV" do
      expect(
        constant_from_runner("print ASSUME_SSL", "ASSUME_SSL" => nil)
      ).to eq("true")
      expect(
        constant_from_runner("print ASSUME_SSL", "ASSUME_SSL" => "false")
      ).to eq("true")
    end

    it "hardcodes SOLID_QUEUE_IN_PUMA to true regardless of ENV" do
      expect(
        constant_from_runner("print SOLID_QUEUE_IN_PUMA", "SOLID_QUEUE_IN_PUMA" => nil)
      ).to eq("true")
      expect(
        constant_from_runner("print SOLID_QUEUE_IN_PUMA", "SOLID_QUEUE_IN_PUMA" => "false")
      ).to eq("true")
    end
  end

  describe "database YAML" do
    # config/database.yml loads before the constants initializer, so it
    # resolves ENV -> credentials inline. A fresh boot reads the rendered file.
    it "uses the credential Postgres values by default" do
      expect(
        constant_from_runner(
          "c = ActiveRecord::Base.connection_db_config.configuration_hash; " \
          "print [c[:host], c[:username], c[:password], c[:port]].join('|')"
        )
      ).to eq("postgres|postgres|password|5432")
    end

    it "keeps ENV precedence over credentials" do
      expect(
        constant_from_runner(
          "print ActiveRecord::Base.connection_db_config.configuration_hash[:host]",
          "POSTGRES_HOST" => "db.example"
        )
      ).to eq("db.example")
    end
  end

  describe "infrastructure YAML" do
    it "scopes the test Redis URL to the parallel worker" do
      url = Rails.application.config_for("redis/shared")[:url]
      expected_db = (TEST_ENV_NUMBER.presence || 1).to_i
      expected = URI.parse(REDIS_URL_TEST)
      expected.path = "/#{expected_db}"

      expect(url).to eq(expected.to_s)
    end
  end

  it "declares every catalog constant" do
    CATALOG.each do |name|
      expect(Object.const_defined?(name)).to be(true), "missing constant #{name}"
    end
  end

  it "passes the ENV guard" do
    stdout, stderr, status = Open3.capture3("bin/check_env", chdir: Rails.root.to_s)
    expect(status).to be_success, "bin/check_env failed:\n#{stdout}\n#{stderr}"
  end
end
