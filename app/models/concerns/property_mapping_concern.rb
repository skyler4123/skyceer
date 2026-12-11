# frozen_string_literal: true

# PropertyMappingConcern — Atomic purpose: binds a record to its category's
# PropertyMapping, enforces the mapping's column limits, and seeds empty slots.
#
# Why it exists: category-scoped records must use the category's property schema,
# and the mapping must be assigned before validation rather than by every caller.
# How it works: before_validation assigns category.default_property_mapping on
# create, includes PropertySlotValidationConcern, auto-populates empty property
# slots, and validates that the mapping belongs to the record's category.
# Main associations: none directly; requires the includer to belong_to :category
# and :property_mapping.
module PropertyMappingConcern
  extend ActiveSupport::Concern

  included do
    include PropertySlotValidationConcern

    # Import sets this flag so a CSV row with blank property cells cannot be
    # silently filled with random seed data. Default off — normal record
    # creation keeps the existing behavior.
    attr_accessor :skip_property_auto_population

    before_validation :ensure_property_mapping, on: :create
    before_validation :auto_populate_property_fields, on: [ :create, :update ]
    validate :category_matches_property_mapping_category
  end

  # PDP: slot keys whose effective class is sensitive (see PropertyMapping).
  def sensitive_property_keys
    property_mapping&.sensitive_property_keys || []
  end

  # PDP: mask sensitive slot values in a serialized hash unless the actor is
  # allowed to see them (owner/platform staff/self — decided by controllers).
  # Read payloads only: edit forms must receive real values to round-trip.
  def masked_property_values(values, allowed:)
    return values if allowed

    sensitive = sensitive_property_keys
    values.each_with_object({}) do |(key, value), masked|
      masked[key] = sensitive.include?(key.to_s) && value.present? ? "••••••" : value
    end
  end

  private

  def ensure_property_mapping
    return if property_mapping.present?
    return unless category.present?

    self.property_mapping = category.default_property_mapping
  end

  def auto_populate_property_fields
    return if skip_property_auto_population
    return unless respond_to?(:property_mapping) && property_mapping.present?

    metadata = property_mapping.properties || []
    property_keys = metadata.map { |e| e["key"] }.compact
    return if property_keys.empty?
    return unless property_keys.any? { |k| respond_to?(k) }
    return if property_keys.any? { |k| respond_to?(k) && send(k).present? }

    Seed::PropertyPopulator.populate(self)
  end

  def category_matches_property_mapping_category
    return unless category.present? && property_mapping.present?

    if category_id != property_mapping.category_id
      errors.add(:property_mapping, "category must match record's category")
    end
  end
end
