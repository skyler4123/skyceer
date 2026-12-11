# frozen_string_literal: true

require "rails_helper"

RSpec.describe Employees::SearchQueryService do
  it_behaves_like "dynamic search query service" do
    let(:service_class) { described_class }
    let(:resource_name) { "employees" }
    let(:index_class) { Employee }
    let(:record) { ->(company:, category:, **attrs) { create(:employee, company: company, category: category, **attrs) } }
  end

  # PDP Option B: only slots labelled sensitive for the resolved category are
  # rejected; none/unlabeled slots search and filter normally (shared examples).
  describe "PDP sensitive slots" do
    let(:company) { create(:company) }
    let(:category) { Seed::CategoryService.find_or_create_for(company: company, resource_name: "employees") }

    def build_service(label)
      category.default_property_mapping.update!(metadata: { "properties" => [
        { "key" => "property_string_1", "name" => "Bank account", "type" => "string", "personal_data_class" => label },
        { "key" => "property_integer_1", "name" => "Team size", "type" => "integer", "personal_data_class" => label }
      ] })
      category.default_property_mapping.table_configs.destroy_all
      TableConfig.create!(company: company, category: category,
        property_mapping: category.default_property_mapping, resource_name: "employees",
        metadata: { "columns" => [
          { "key" => "name", "name" => "Name", "visible" => true, "search" => true },
          { "key" => "property_string_1", "name" => "Bank account", "visible" => false, "search" => true },
          { "key" => "property_integer_1", "name" => "Team size", "visible" => true,
            "filter" => { "type" => "range", "active" => true, "buckets" => [ [ nil, 100 ], [ 100, nil ] ] } }
        ] })
      described_class.new(company: company, params: ActionController::Parameters.new(
        { category_id: category.id, q: "123", filters: { "property_integer_1" => ":100" } }
      ))
    end

    it "rejects sensitive search attributes and filters for the category (failure contract)" do
      service = build_service("sensitive")

      expect(service.search_options[:attributes_to_search_on]).to eq([ "name" ])
      expect(service.filter_string).not_to include("property_integer_1")
    end

    it "searches and filters none/unlabeled slots normally (success)" do
      service = build_service("none")

      expect(service.search_options[:attributes_to_search_on]).to eq([ "name", "property_string_1" ])
      expect(service.filter_string).to include("property_integer_1 < 100")
    end
  end
end
