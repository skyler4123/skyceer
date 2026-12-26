# frozen_string_literal: true

require "rails_helper"

# Proves the S3PublicEndpoint prepend signs presigned URLs with the
# service's public_endpoint_url (storage.yml attribute) while server-side
# operations keep the internal client, and stays dormant when the
# attribute is absent. Presigning is local cryptography (no network), so
# fake credentials are enough; RustFS acceptance of the signed public
# URL is covered by the manual smoke in docs/ENVIRONMENT.md.
RSpec.describe Storage::S3PublicEndpoint do
  let(:key) { "testkey/photo.png" }
  let(:options) do
    {
      bucket: "skyceer-test",
      endpoint: "http://storage:9000",
      access_key_id: "test-access-key",
      secret_access_key: "test-secret-key",
      region: "us-east-1",
      force_path_style: true,
      request_checksum_calculation: "when_required"
    }
  end

  def build_service(public_endpoint_url: "http://localhost:9000", **overrides)
    ActiveStorage::Service::S3Service.new(**options.merge(overrides), public_endpoint_url: public_endpoint_url)
  end

  def url_args
    { expires_in: 60, disposition: "attachment", filename: ActiveStorage::Filename.new("photo.png"), content_type: "image/png" }
  end

  def direct_upload_args
    { expires_in: 60, content_type: "image/png", content_length: 123, checksum: "1B2M2Y8AsgTpgAmY7PhCfg==" }
  end

  describe "#url" do
    it "signs the download URL with the public endpoint" do
      url = build_service.url(key, **url_args)

      expect(url).to start_with("http://localhost:9000/skyceer-test/testkey/photo.png?")
      expect(url).to include("X-Amz-Signature=")
    end

    it "builds public (unsigned) URLs on the public endpoint when public: true" do
      url = build_service(public: true).url(key, **url_args.merge(disposition: "inline"))

      expect(url).to start_with("http://localhost:9000/skyceer-test/testkey/photo.png")
      expect(url).not_to include("X-Amz-Signature=")
    end

    it "stays dormant on the internal endpoint when public_endpoint_url is absent" do
      url = build_service(public_endpoint_url: nil).url(key, **url_args)

      expect(url).to start_with("http://storage:9000/skyceer-test/testkey/photo.png?")
    end

    it "stays dormant when public_endpoint_url equals the internal endpoint" do
      url = build_service(public_endpoint_url: "http://storage:9000").url(key, **url_args)

      expect(url).to start_with("http://storage:9000/skyceer-test/testkey/photo.png?")
    end

    it "derives the attribute from the named service configuration when initializer values are absent (pre-built singleton)" do
      # Distinct internal endpoint: the dormant fallback would sign with
      # internal.test, so storage:9000 proves the public_endpoint_url was
      # derived from the named rustfs_local configuration (test credential).
      service = build_service(public_endpoint_url: nil, endpoint: "http://internal.test:9000")
      service.name = :rustfs_local
      service.instance_variable_set(:@public_options, nil)
      url = service.url(key, **url_args)

      expect(url).to start_with("http://storage:9000/skyceer-test/testkey/photo.png?")
    end
  end

  describe "#url_for_direct_upload" do
    it "signs the PUT URL with the public endpoint" do
      url = build_service.url_for_direct_upload(key, **direct_upload_args)

      expect(url).to start_with("http://localhost:9000/skyceer-test/testkey/photo.png?")
      expect(url).to include("X-Amz-Signature=")
    end

    it "stays dormant on the internal endpoint when public_endpoint_url is absent" do
      url = build_service(public_endpoint_url: nil).url_for_direct_upload(key, **direct_upload_args)

      expect(url).to start_with("http://storage:9000/skyceer-test/testkey/photo.png?")
    end
  end

  describe "internal client" do
    it "keeps server-side operations on the internal endpoint" do
      expect(build_service.client.client.config.endpoint.to_s).to include("storage:9000")
    end
  end
end
