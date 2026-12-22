# frozen_string_literal: true

# CompanyPaymentMethodAppointment — Atomic purpose: atomic row binding a global
# PaymentMethod to a tenant scope (Company default or Branch). See
# docs/PAYMENT_METHODS.md.
#
# Why it exists: connects the global gateway catalog to the company/branch that
# offers it, carrying the merchant bank identity (merchant_number/name/id) used
# at POS pay time.
#
# How to use: company rows seed on company init; branch rows copy on branch
# create; owners edit merchant fields via the Payments dashboard / branch modal.
#
# How it works: a branch row requires an active company-level row for the same
# method; company lifecycle flips cascade to branches. company_id derives from
# the appoint scope via SetDefaultCompanyConcern.
#
# Main associations: belongs_to :company, :payment_method.
class CompanyPaymentMethodAppointment < ApplicationRecord
  include SetDefaultCompanyConcern

  attribute :permission_resource_name, :string, default: -> { self.name }

  enum :lifecycle_status, LIFECYCLE_STATUS, prefix: true
  enum :workflow_status, WORKFLOW_STATUS, prefix: true
  enum :business_type, { online: 0, in_store: 1, recurring: 2 }
  belongs_to :company
  belongs_to :payment_method
  validates :name, presence: true, length: { maximum: 255 }
  validates :code, presence: true, uniqueness: { scope: :company_id, message: "This payment method code is already assigned to this company group." }
  validates :business_type, presence: true
  validate :payment_method_country_matches_company

  after_update :cascade_lifecycle_to_branch_appointments, if: :saved_change_to_lifecycle_status?
  after_update :sync_branch_appointments_on_external_qr_activation, if: :external_qr_just_activated?

  private

  # External QR is opt-in after branches may already exist, and branch rows
  # are only copied at branch creation — so activation (not creation) must
  # materialize them. Scoped to External QR; other methods keep the
  # copy-on-create behaviour.
  def external_qr_just_activated?
    saved_change_to_lifecycle_status? && lifecycle_status == "active" &&
      payment_method&.payment_mode == "external_qr"
  end

  def sync_branch_appointments_on_external_qr_activation
    company.branches.find_each do |branch|
      BranchPaymentMethodAppointment.find_or_create_by!(
        branch: branch,
        payment_method: payment_method,
        company: company
      ) do |a|
        a.name = "#{name} for #{branch.name}"
        a.code = "#{code}-BR-#{SecureRandom.hex(3).upcase}"
        a.business_type = business_type
        a.lifecycle_status = :active
        a.workflow_status = workflow_status
        a.merchant_number = merchant_number
        a.merchant_name = merchant_name
        a.merchant_id = merchant_id
      end
    end
  end

  def payment_method_country_matches_company
    return unless payment_method && company
    return if payment_method.country_before_type_cast == company.country_before_type_cast

    errors.add(:payment_method, "country (#{payment_method.country_before_type_cast}) does not match company country (#{company.country_before_type_cast})")
  end

  def cascade_lifecycle_to_branch_appointments
    BranchPaymentMethodAppointment
      .where(company_id: company_id, payment_method_id: payment_method_id)
      .update_all(lifecycle_status: lifecycle_status)
  end
end
