# Demo seeding for development and test.
#
# Production never runs this: Seed::EnvironmentGuard raises outside
# development/test, and db/seeds.rb calls the guard before reaching this class.
# Production global data is ensured at server boot by Seed::Global::Seeder.
#
# Order matters: the reset deletes the global payment-method catalogs, so
# Seed::Global::Seeder must run again before companies are created (company init
# creates payment-method appointments from those catalogs).
class Seed::DemoService
  def self.run!
    Seed::EnvironmentGuard.ensure_allowed!

    puts "\n\n🚀 Starting Full Database Seeding..."
    puts "========================================================="

    Seed::ResetService.call
    Seed::Global::Seeder.ensure_all!

    seed_demo_data!

    count_summary

    puts "\n========================================================="
    puts "🎉 Seeding is complete! Database is ready to use. 🎉"
    puts "========================================================="
    # Clear cache to force sign in for current sign in account
    Rails.cache.clear
    true
  end

  def self.seed_demo_data!
    # User — demo staff come from the allowlists (constants.rb), first entries.
    super_admin_1_email, super_admin_2_email = SYSTEM_SUPER_ADMIN_EMAILS.first(2)
    admin_1_email, admin_2_email = SYSTEM_ADMIN_EMAILS.first(2)
    super_admin_1 = User.find_by(email: super_admin_1_email) || Seed::UserService.create(email: super_admin_1_email, system_role: :super_admin)
    super_admin_2 = User.find_by(email: super_admin_2_email) || Seed::UserService.create(email: super_admin_2_email, system_role: :super_admin)
    admin_1 = User.find_by(email: admin_1_email) || Seed::UserService.create(email: admin_1_email, system_role: :admin)
    admin_2 = User.find_by(email: admin_2_email) || Seed::UserService.create(email: admin_2_email, system_role: :admin)

    user_1 = User.find_by(email: "user_1@company1.com") || Seed::UserService.create(email: "user_1@company1.com", system_role: :company_owner)
    user_2 = User.find_by(email: "user_1@company2.com") || Seed::UserService.create(email: "user_1@company2.com", system_role: :company_owner)
    user_1.address = Seed::AddressService.create
    user_2.address = Seed::AddressService.create

    # Create company groups
    company_1 = Seed::CompanyService.create(
      user: user_1, name: "Grocery 1", email: "retail_us@company1.com",
      description: "A group for multiple retail branch branches",
      business_type: RETAIL_INIT_COMPANY_GROUP_BUSINESS_TYPE,
      country: :us, currency: :usd, timezone: :minus_5
    )
    company_2 = Seed::CompanyService.create(
      user: user_2, name: "Grocery VN", email: "retail_vn@company2.com",
      description: "A group for multiple retail branch branches",
      business_type: RETAIL_INIT_COMPANY_GROUP_BUSINESS_TYPE,
      country: :vn, currency: :vnd, timezone: :plus_7,
      address_line_1: "123 Le Loi Street", city: "Ho Chi Minh City"
    )
    company_3 = Seed::CompanyService.create(
      user: user_2, name: "Smile Dental Center", email: "hospital@company3.com",
      description: "A multi-specialty dental clinic group",
      business_type: :hospital,
      country: :vn, currency: :vnd, timezone: :plus_7
    )
    company_4 = Seed::CompanyService.create(
      user: user_2, name: "Sunrise Hotel", email: "hotel@company4.com",
      description: "A lakeside hotel group",
      business_type: :hotel,
      country: :vn, currency: :vnd, timezone: :plus_7
    )

    Seed::RetailEnrichService.new(company: company_1, user: user_1, email: "retail_us@company1.com")
    Seed::RetailEnrichService.new(company: company_2, user: user_2, email: "retail_vn@company2.com")
    Seed::HospitalEnrichService.new(company: company_3, user: user_2, email: "hospital@company3.com")
    Seed::HotelEnrichService.new(company: company_4, user: user_2, email: "hotel@company4.com")

    # Exam demo rows for every company: question bank, exams across every
    # workflow status, assignments, attempts across the lifecycle, and cached
    # summaries. Uses the real exam services so snapshots/scoring stay valid.
    [ company_1, company_2, company_3, company_4 ].each do |company|
      Seed::ExamSampleService.seed_for(company: company)
    end

    # Payroll and Performance both open on the current month. Guarantee the
    # owner (and every employee) has a current-month payroll row, and give the
    # owner a paid order plus an active KPI rule so neither page is empty.
    [ company_1, company_2, company_3, company_4 ].each do |company|
      Seed::PayrollService.ensure_current_month!(company: company)
      Seed::KpiService.create_samples!(company: company)
    end

    # Audit-trail demo rows for the read-only config log pages (2 per config).
    [ company_1, company_2, company_3, company_4 ].each do |company|
      Seed::ConfigLogService.seed_for(company: company)
    end

    # Demo storage usage (510 MB of files + 13 days of scan history ending
    # yesterday) so Storage Statistics, Storage Logs, and a live
    # CounterUsageJob run have data in dev. See docs/STORAGE.md §7.
    [ company_1, company_2, company_3, company_4 ].each do |company|
      Seed::StorageUsageService.seed_for(company: company)
    end

    # Internal AI question log for /admin/ai_chat_messages. Rows mirror the
    # capture endpoint; model callbacks fill snapshots, labels, fingerprint.
    Seed::AiChatMessageService.create_samples!(
      companies: [ company_1, company_2, company_3, company_4 ],
      reviewers: [ super_admin_1, admin_1 ]
    )
  end
  private_class_method :seed_demo_data!

  # Prints a cleanly formatted summary of record counts for all models.
  def self.count_summary
    puts "\n📊 Seeding Summary (Record Counts)"
    puts "----------------------------------------"

    skip_models = [ ApplicationRecord, Current ]

    # Iterate through all model files
    Dir[Rails.root.to_s + "/app/**/models/*.rb"].each do |file|
      begin
        file_name = file.split("/").last
        class_name = file_name.sub(".rb", "").camelize

        # Safely get the model class
        model_class = class_name.constantize

        # Skip base classes and models that don't respond to count
        next if skip_models.include?(model_class) || !model_class.respond_to?(:count)

        # Print the count with aligned text
        # Using ljust to align the class names beautifully
        puts "  👉 #{model_class.to_s.ljust(25)}: #{model_class.count}"
      rescue NameError
        # Silently skip files that aren't valid class constants (e.g., concerns)
        next
      rescue => e
        puts "  ❌ Error processing #{class_name}: #{e.message}"
      end
    end
    puts "----------------------------------------"
  end
  private_class_method :count_summary
end
