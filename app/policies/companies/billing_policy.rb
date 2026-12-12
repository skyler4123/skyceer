# frozen_string_literal: true

class Companies::BillingPolicy < ApplicationPolicy
  def show?
    record.can?(:read, CompanyOrder)
  end

  # Owner-only: cancelling auto-renewal is a company-owner action, unlike the
  # broader billing read permission. The controller re-checks the signed-in
  # account is the company owner before running the service.
  def cancel_auto_renewal?
    record.owner_role?
  end
end
