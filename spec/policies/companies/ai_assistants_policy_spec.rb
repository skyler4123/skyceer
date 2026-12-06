# frozen_string_literal: true

require "rails_helper"

RSpec.describe Companies::AiAssistantsPolicy do
  let(:company) { create(:company) }
  let(:employee) { company.employees.first }

  it "allows any employee to open and use the assistant" do
    expect(described_class.new(employee, employee).show?).to be(true)
    expect(described_class.new(employee, employee).create?).to be(true)
  end
end
