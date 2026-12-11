# frozen_string_literal: true

# Consent records and data-subject requests are proof rows. When a normal
# user's account is erased, these rows survive with the opaque user uuid as
# a tombstone (proof that user <id> consented / was erased, company <id>),
# detached from any live User row. Dropping the FKs lets the uuid outlive
# the deleted user; the columns themselves never stored name/email.
# data_subject_requests.company_id also becomes nullable: an account-level
# erasure receipt is not owned by a single company.
class TombstoneUserIdsOnConsentAndSubjectRequests < ActiveRecord::Migration[8.1]
  def up
    remove_foreign_key :consent_records, :users
    remove_foreign_key :data_subject_requests, :users
    change_column_null :data_subject_requests, :company_id, true
  end

  def down
    change_column_null :data_subject_requests, :company_id, false
    add_foreign_key :data_subject_requests, :users
    add_foreign_key :consent_records, :users
  end
end
