# Company-created system records that every environment needs.
#
# Called from Company#after_create (after the business-type init so the owner
# employee gets a real seeded category). Owner role/policy/employee and the
# wallet stay in the model because tests and system companies create them
# without running business-type init.
class Seed::InitService
  def self.call(company:)
    if company.business_type_retail?
      Seed::RetailInitService.call(company: company)
    elsif company.business_type_hospital?
      Seed::HospitalInitService.call(company: company)
    elsif company.business_type_hotel?
      Seed::HotelInitService.call(company: company)
    elsif company.business_type_restaurant? || company.business_type_education? || company.business_type_fitness?
      Seed::GenericInitService.call(company: company)
    end

    Seed::TaxService.ensure_neutral_code!(company: company)
    Seed::OperationService.seed_defaults!(company: company)
    company.setup_payment_method_appointments
    true
  end
end
