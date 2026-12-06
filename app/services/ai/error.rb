# frozen_string_literal: true

# Error raised by a third-party AI provider. `code` is a symbol for callers
# (e.g. :rate_limited, :unauthorized), `status` is the HTTP status when the
# failure came from the provider.
module Ai
  class Error < StandardError
    attr_reader :provider, :code, :status

    def initialize(message, provider: nil, code: nil, status: nil)
      super(message)
      @provider = provider
      @code = code
      @status = status
    end
  end
end
