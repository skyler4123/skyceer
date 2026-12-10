# frozen_string_literal: true

# TopUps::Error — the shared error type for the top-up purchase flow and the
# gateway initiation path (Payments::InitiateService).
module TopUps
  class Error < StandardError; end
end
