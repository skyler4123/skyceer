# frozen_string_literal: true

# Internal service-to-service base. It deliberately skips the browser session:
# the Go streamer authenticates with the HMAC below, not a cookie.
class Internal::BaseController < ApplicationController
  skip_before_action :authenticate
  before_action :verify_internal_signature

  private

  def verify_internal_signature
    valid = ::Ai::Chat::InternalSignature.valid?(
      secret: AI_STREAM_INTERNAL_SECRET,
      timestamp: request.headers["X-Internal-Timestamp"],
      signature: request.headers["X-Internal-Signature"],
      method: request.request_method,
      path: request.path,
      body: request.raw_post
    )

    return if valid

    render json: { errors: [ "Unauthorized" ] }, status: :unauthorized
  end
end
