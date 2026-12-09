# frozen_string_literal: true

# Domain error for employee login provisioning. Messages are safe to show to
# the company owner in a toast; they never include credentials or internal IDs.
module Employees
  class Error < StandardError; end
end
