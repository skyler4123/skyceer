require 'rails_helper'

RSpec.describe "PropertyMapping personal-data classification (PDP)", type: :model do
  let(:company) { create(:company) }

  def mapping_for(resource_name, properties)
    category = create(:category, company: company, resource_name: resource_name)
    create(:property_mapping, company: company, category: category,
           metadata: { "properties" => properties })
  end

  describe "effective classification defaults" do
    it "defaults unlabeled fields on person resources to sensitive" do
      mapping = mapping_for("employees", [ { "key" => "property_string_1", "name" => "Cost Center", "type" => "string" } ])

      expect(mapping.effective_personal_data_class(mapping.properties.first)).to eq("sensitive")
      expect(mapping.sensitive_property_keys).to eq([ "property_string_1" ])
    end

    it "defaults unlabeled fields on non-person resources to none" do
      mapping = mapping_for("products", [ { "key" => "property_string_1", "name" => "Skin Type", "type" => "string" } ])

      expect(mapping.effective_personal_data_class(mapping.properties.first)).to eq("none")
      expect(mapping.sensitive_property_keys).to eq([])
    end

    it "honours an explicit label over the default" do
      mapping = mapping_for("employees", [
        { "key" => "property_string_1", "name" => "Team", "type" => "string", "personal_data_class" => "basic" },
        { "key" => "property_string_2", "name" => "Shoe size", "type" => "string", "personal_data_class" => "none" }
      ])

      expect(mapping.sensitive_property_keys).to eq([])
      expect(mapping.effective_personal_data_class(mapping.properties[0])).to eq("basic")
    end
  end

  describe "validation (failure contract)" do
    it "rejects an unknown personal_data_class and saves nothing" do
      mapping = mapping_for("products", [ { "key" => "property_string_1", "name" => "Skin Type", "type" => "string" } ])

      expect {
        mapping.update!(metadata: { "properties" => [
          { "key" => "property_string_1", "name" => "Skin Type", "type" => "string", "personal_data_class" => "secret" }
        ] })
      }.to raise_error(ActiveRecord::RecordInvalid)

      expect(mapping.reload.properties.first["personal_data_class"]).to be_nil
    end
  end

  describe "table config sync" do
    it "adds sensitive columns hidden and non-sensitive columns visible" do
      mapping = mapping_for("employees", [])
      config = mapping.default_table_config

      mapping.update!(metadata: { "properties" => [
        { "key" => "property_string_1", "name" => "Bank account", "type" => "string", "personal_data_class" => "sensitive" },
        { "key" => "property_string_2", "name" => "Team", "type" => "string", "personal_data_class" => "basic" }
      ] })

      columns = config.reload.columns.index_by { |c| c["key"] }
      expect(columns["property_string_1"]["visible"]).to be(false)
      expect(columns["property_string_2"]["visible"]).to be(true)
    end
  end

  describe "record masking" do
    it "masks sensitive slot values unless allowed, and leaves other values intact" do
      category = create(:category, company: company, resource_name: "employees")
      mapping = create(:property_mapping, company: company, category: category,
        metadata: { "properties" => [
          { "key" => "property_string_1", "name" => "Bank account", "type" => "string", "personal_data_class" => "sensitive" },
          { "key" => "property_string_2", "name" => "Team", "type" => "string", "personal_data_class" => "basic" }
        ] })
      employee = create(:employee, company: company, category: category, property_mapping: mapping,
                       property_string_1: "123-456", property_string_2: "Alpha")

      masked = employee.masked_property_values({ "property_string_1" => "123-456", "property_string_2" => "Alpha" }, allowed: false)
      expect(masked["property_string_1"]).to eq("••••••")
      expect(masked["property_string_2"]).to eq("Alpha")

      unmasked = employee.masked_property_values({ "property_string_1" => "123-456" }, allowed: true)
      expect(unmasked["property_string_1"]).to eq("123-456")
    end
  end
end
