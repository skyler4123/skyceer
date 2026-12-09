# frozen_string_literal: true

# AiChatMessage::SearchConcern — Atomic purpose: Meilisearch index declaration
# for the internal AI question log.
#
# Why it exists: admins search question text across all companies; PostgreSQL
# is only used for exact filters and the label aggregation.
# How it works: includes Meilisearch::Rails and registers INDEXED_COLUMNS,
# SEARCHABLE_COLUMNS, and FILTERABLE_COLUMNS intersected with the actual schema.
# Main associations: none directly.
module AiChatMessage::SearchConcern
  extend ActiveSupport::Concern

  INDEXED_COLUMNS = %w[
    id content company_id employee_id language triage_status created_at
    content_fingerprint
  ].freeze

  SEARCHABLE_COLUMNS = %w[content].freeze

  FILTERABLE_COLUMNS = %w[
    company_id employee_id language triage_status created_at content_fingerprint
  ].freeze

  included do
    include Meilisearch::Rails

    indexed_columns    = column_names & INDEXED_COLUMNS
    searchable_columns = column_names & SEARCHABLE_COLUMNS
    filterable_columns = column_names & FILTERABLE_COLUMNS

    meilisearch(
      synchronous: false,
      enqueue: ->(record, remove) { MeilisearchIndexJob.perform_later(record.class.name, record.id, remove) }
    ) do
      attribute(*indexed_columns)

      searchable_attributes searchable_columns
      filterable_attributes filterable_columns
    end
  end
end
