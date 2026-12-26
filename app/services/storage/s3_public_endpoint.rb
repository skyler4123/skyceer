# frozen_string_literal: true

module Storage
  # Prepended to ActiveStorage::Service::S3Service (see
  # config/initializers/storage_public_endpoint.rb). Signs presigned URLs
  # with the service's `public_endpoint_url` from storage.yml while every
  # server-side operation (upload, download, delete, exist?) keeps using
  # the internal `endpoint` from the same block.
  #
  # Why: in Docker the internal endpoint host (`storage`) only resolves
  # inside the compose network, so presigned URLs carrying it are dead in
  # the host browser ("images broken, app fine" — docs/ENVIRONMENT.md
  # §1.2). SigV4 signatures cover the Host header, so a signed URL cannot
  # simply be rewritten to the public host; it must be signed with the
  # public endpoint. This module therefore builds a second bucket on a
  # client configured with the service's `public_endpoint_url` and uses
  # it only in the three presigning paths: `private_url`, `public_url`,
  # and `url_for_direct_upload`.
  #
  # The attribute is per-service: every storage.yml S3 block declares its
  # own internal + optional public endpoint. When `public_endpoint_url`
  # is absent (or equal to the internal endpoint) the module is dormant
  # and every presign falls through to the stock S3Service via `super` —
  # correct for hosted S3/R2 where one endpoint serves both audiences.
  #
  # The public bucket is built lazily on first presign, not in
  # `initialize`: an instance built before this prepend was registered
  # never ran this module's `initialize` (see
  # config/initializers/storage_public_endpoint.rb for why registration
  # happens during the initializer phase). For such instances the
  # attribute and client options are derived from the instance's named
  # service configuration instead of the stored initializer values.
  #
  # Namespace note: this lives under Storage:: (app-owned) rather than
  # ActiveStorage:: because the gem's loader owns the ActiveStorage
  # constant and Zeitwerk will not register app autoloads beneath it.
  module S3PublicEndpoint
    def initialize(bucket:, upload: {}, public: false, public_endpoint_url: nil, **options)
      super(bucket: bucket, upload: upload, public: public, **options)
      @public_options = options
      @public_endpoint_url = public_endpoint_url
    end

    def url_for_direct_upload(key, expires_in:, content_type:, content_length:, checksum:, custom_metadata: {})
      return super unless public_bucket

      instrument :url, key: key do |payload|
        generated_url = public_object_for(key).presigned_url(:put, expires_in: expires_in.to_i,
          content_type: content_type, content_length: content_length, content_md5: checksum,
          metadata: custom_metadata, whitelist_headers: [ "content-length" ], **upload_options)

        payload[:url] = generated_url

        generated_url
      end
    end

    private
      def public_bucket
        unless defined?(@public_bucket_computed)
          @public_bucket_computed = true
          @public_bucket = build_public_bucket if public_endpoint?
        end

        @public_bucket
      end

      def public_endpoint?
        configured_public_endpoint_url.present? && configured_public_endpoint_url.to_s != bucket.client.config.endpoint.to_s
      end

      def build_public_bucket
        Aws::S3::Resource.new(**public_options).bucket(bucket.name)
      end

      def configured_public_endpoint_url
        stored = defined?(@public_endpoint_url) ? @public_endpoint_url : nil
        return stored if stored.present?

        config = named_service_config
        config&.dig(:public_endpoint_url) || config&.dig("public_endpoint_url")
      end

      def public_options
        base = (defined?(@public_options) && @public_options) || named_service_options
        base.merge(endpoint: configured_public_endpoint_url)
      end

      def named_service_options
        config = named_service_config
        return {} unless config

        # :service, :bucket, and :public_endpoint_url are S3Service#
        # initialize keywords, not AWS client options — strip them
        # before handing the rest to Resource.
        options = config.except(:service, "service", :bucket, "bucket", :public_endpoint_url, "public_endpoint_url").to_h.deep_symbolize_keys
        options.delete(:service)
        options.delete(:bucket)
        options.delete(:public_endpoint_url)
        options
      rescue StandardError
        {}
      end

      def named_service_config
        return nil unless name

        configurations = Rails.application.config.active_storage.service_configurations
        configurations&.dig(name) || configurations&.dig(name.to_s)
      rescue StandardError
        nil
      end

      def public_object_for(key)
        public_bucket.object(key)
      end

      def private_url(key, expires_in:, filename:, disposition:, content_type:, **client_opts)
        return super unless public_bucket

        public_object_for(key).presigned_url(:get, expires_in: expires_in.to_i,
          response_content_disposition: content_disposition_with(type: disposition, filename: filename),
          response_content_type: content_type, **client_opts)
      end

      def public_url(key, **client_opts)
        return super unless public_bucket

        public_object_for(key).public_url(**client_opts)
      end
  end
end
