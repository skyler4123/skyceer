require 'rails_helper'

RSpec.describe "Personal data classification registry", type: :model do
  it "registers only real columns for every classified model" do
    PERSONAL_DATA_FIELDS.each do |model_name, classes|
      model = model_name.constantize
      (classes[:basic] + classes[:sensitive]).each do |field|
        expect(model.column_names).to include(field), "#{model_name}.#{field} is registered but is not a column"
      end
    end
  end

  it "registers only email as basic personal data on User" do
    expect(PERSONAL_DATA_FIELDS.fetch("User").fetch(:basic)).to match_array(%w[email])
    expect(PERSONAL_DATA_FIELDS.fetch("User").fetch(:sensitive)).to be_empty
  end

  it "classifies employee salary, allowance, bank account and tax id as sensitive" do
    expect(PERSONAL_DATA_FIELDS.fetch("Employee").fetch(:sensitive)).to include(
      "monthly_salary_cents", "monthly_allowance_cents", "bank_account", "tax_id"
    )
  end

  it "keeps employee sensitive fields out of the employees API payload" do
    employee = create(:employee, bank_account: "123456789", monthly_salary_cents: 999_00, monthly_allowance_cents: 100_00, tax_id: "0123456789")

    payload = Companies::EmployeesController.new.send(:format_employee, employee)

    expect(payload.keys).not_to include("bank_account", "monthly_salary_cents", "monthly_allowance_cents", "tax_id")
  end
end
