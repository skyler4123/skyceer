# frozen_string_literal: true

# Prepend the public-endpoint presigning behavior to the stock S3 service
# (see app/services/storage/s3_public_endpoint.rb).
#
# This must happen while config/initializers run, BEFORE any code loads
# ActiveStorage::Blob: loading Blob fires the engine's
# on_load(:active_storage_blob) hook, which builds Blob.service from
# storage.yml — and a stock S3Service#initialize rejects the
# `public_endpoint_url` config key (it would leak into
# Aws::S3::Resource options). The existing storage.rb initializer
# triggers that load from its after_initialize callback, so waiting for
# our own after_initialize (registered later) is too late.
#
# The module file is required by path because app autoloads are not set
# up yet during the initializer phase (the main autoloader is configured
# by a finisher initializer afterwards). The gem's S3Service likewise is
# not autoloaded — it activates the aws-sdk-s3 gem and is required on
# demand — so require it before prepending.
require "active_storage/service/s3_service"
require Rails.root.join("app/services/storage/s3_public_endpoint").to_s

ActiveStorage::Service::S3Service.prepend(Storage::S3PublicEndpoint)
