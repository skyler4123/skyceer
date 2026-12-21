# frozen_string_literal: true

require "rails_helper"

RSpec.describe "ResourceUsageChargeable callbacks" do
  let(:company) { create(:company, :without_signup_promo) }
  let(:branch) { create(:branch, company: company) }
  let(:wallet) { company.company_wallet }

  before do
    CompanyCreditDeduction::ResourceUsageService::CHARGEABLE_TYPES.each { |t| wallet.claim_resource_usage!(t) }
    wallet.refresh_resource_pending_membership
  end

  it "charges when an employee is created" do
    expect { create(:employee, company: company) }
      .to change { wallet.pending_resource_credits(:employee) }
      .by(RESOURCE_USAGE_RATES[:employee])
  end

  it "charges when a customer is created" do
    expect { create(:customer, company: company) }
      .to change { wallet.pending_resource_credits(:customer) }
      .by(RESOURCE_USAGE_RATES[:customer])
  end

  it "charges when a branch is created" do
    expect { create(:branch, company: company) }
      .to change { wallet.pending_resource_credits(:branch) }
      .by(RESOURCE_USAGE_RATES[:branch])
  end

  it "charges when a service is created" do
    expect { Seed::ServiceService.create(company: company, branch: branch) }
      .to change { wallet.pending_resource_credits(:service) }
      .by(RESOURCE_USAGE_RATES[:service])
  end

  it "charges when a facility is created" do
    expect { create(:facility, company: company) }
      .to change { wallet.pending_resource_credits(:facility) }
      .by(RESOURCE_USAGE_RATES[:facility])
  end

  it "charges when an event is created" do
    expect { create(:event, company: company) }
      .to change { wallet.pending_resource_credits(:event) }
      .by(RESOURCE_USAGE_RATES[:event])
  end

  it "does not charge on update" do
    employee = create(:employee, company: company)
    wallet.claim_resource_usage!(:employee)

    expect { employee.update!(name: "Renamed") }
      .not_to change(wallet, :pending_resource_total)
  end

  it "does not charge when the creating transaction rolls back" do
    expect {
      Employee.transaction do
        create(:employee, company: company)
        raise ActiveRecord::Rollback
      end
    }.not_to change(wallet, :pending_resource_total)
  end
end
