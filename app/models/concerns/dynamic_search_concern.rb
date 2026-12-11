# frozen_string_literal: true

# DynamicSearchConcern — Atomic purpose: declares the Meilisearch index for a
# model from its standard and dynamic property columns.
#
# Why it exists: every searchable model needs the same index shape (standard
# columns plus property_string/integer/decimal/boolean/datetime slots), and the
# settings must be evaluated at include time.
# How it works: includes Meilisearch::Rails and registers indexed, searchable,
# and filterable attributes; models can add plain metric columns by defining
# `ms_extra_filterable_columns` before including the concern
# (see docs/MEILISEARCH.md).
# Main associations: none directly.
module DynamicSearchConcern
  extend ActiveSupport::Concern

  PROPERTY_STRING_COLUMNS = (1..5).map { |i| "property_string_#{i}" }.freeze
  PROPERTY_INTEGER_COLUMNS = (1..10).map { |i| "property_integer_#{i}" }.freeze
  PROPERTY_DECIMAL_COLUMNS = (1..5).map { |i| "property_decimal_#{i}" }.freeze
  PROPERTY_BOOLEAN_COLUMNS = (1..5).map { |i| "property_boolean_#{i}" }.freeze
  PROPERTY_DATETIME_COLUMNS = (1..5).map { |i| "property_datetime_#{i}" }.freeze

  PROPERTY_COLUMNS = (PROPERTY_STRING_COLUMNS + PROPERTY_INTEGER_COLUMNS +
    PROPERTY_DECIMAL_COLUMNS + PROPERTY_BOOLEAN_COLUMNS + PROPERTY_DATETIME_COLUMNS).freeze

  STANDARD_COLUMNS = %w[id company_id category_id branch_id name description code title email phone_number workflow_status business_type].freeze

  # Per-model hook: models that need plain metric columns (e.g. Stock quantity/pending)
  # filterable in Meilisearch declare `def self.ms_extra_filterable_columns` BEFORE
  # `include DynamicSearchConcern` — the meilisearch settings block is evaluated at
  # include time, so a later definition would be silently ignored.
  included do
    include Meilisearch::Rails

    standard_columns  = column_names & STANDARD_COLUMNS
    # PDP (owner decision 2026-12-11): person-model slots stay indexed and
    # searchable like every other model — performance is unchanged. The
    # protection is per record, below: a slot whose effective class is
    # sensitive for that record's mapping is nulled in the indexed document,
    # so the sensitive value is never copied into Meilisearch (where it would
    # become a probeable second copy outside payload masking). none/basic
    # (including unlabeled, the default) slots index normally. Relabelling a
    # mapping enqueues a reindex of its records (PropertyMapping callback).
    person_model      = %w[Employee Customer EmployeeProfile EmployeeSubprofile CustomerProfile CustomerSubprofile].include?(name)
    string_columns    = column_names & PROPERTY_STRING_COLUMNS
    number_columns    = column_names & (PROPERTY_INTEGER_COLUMNS + PROPERTY_DECIMAL_COLUMNS)
    boolean_columns   = column_names & PROPERTY_BOOLEAN_COLUMNS
    datetime_columns  = column_names & PROPERTY_DATETIME_COLUMNS
    slot_columns      = string_columns + number_columns + boolean_columns + datetime_columns
    extra_filterable  = respond_to?(:ms_extra_filterable_columns) ? Array(ms_extra_filterable_columns) & column_names : []

    indexed_attributes = standard_columns + slot_columns + extra_filterable
    searchable_columns = (standard_columns & %w[name description code title email phone_number]) + string_columns + number_columns
    filterable_columns = (standard_columns & %w[company_id category_id branch_id workflow_status business_type]) +
      number_columns + boolean_columns + datetime_columns + extra_filterable

    meilisearch(
      synchronous: false,
      enqueue: ->(record, remove) { MeilisearchIndexJob.perform_later(record.class.name, record.id, remove) }
    ) do
      if person_model
        attribute(*(standard_columns + extra_filterable))
        slot_columns.each do |slot|
          attribute slot.to_sym do
            sensitive_property_keys.include?(slot) ? nil : public_send(slot)
          end
        end
      else
        attribute(*indexed_attributes)
      end

      searchable_attributes searchable_columns
      filterable_attributes filterable_columns
    end
  end
end
