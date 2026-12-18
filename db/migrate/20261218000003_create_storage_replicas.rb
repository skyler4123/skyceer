# frozen_string_literal: true

# Per-file copy ledger for a storage campaign (see docs/STORAGE.md §10): one
# row per StoredFile original, tracking pending -> copying -> verified /
# failed, plus the promotion flip (promoted_at) and old-copy purge (cleaned).
# Variants are not tracked: they regenerate on the target after promotion.
#
# stored_file_id cascades because the cleanup jobs are enqueued from
# StoredFile#before_destroy with captured key+provider args — the ledger row
# may be gone by the time the job runs, and the job must not need it.
class CreateStorageReplicas < ActiveRecord::Migration[8.1]
  def change
    create_table :storage_replicas, id: :uuid, default: -> { "uuidv7()" } do |t|
      t.uuid     :campaign_id, null: false
      t.uuid     :stored_file_id, null: false
      t.string   :blob_key, null: false
      t.bigint   :byte_size, null: false, default: 0
      t.string   :checksum
      t.integer  :status, null: false, default: 0
      t.integer  :attempts, null: false, default: 0
      t.text     :last_error
      t.datetime :last_attempt_at
      t.datetime :verified_at
      t.datetime :promoted_at
      t.datetime :cleaned_at

      # --- System Fields ---
      t.integer    :lifecycle_status, index: true
      t.integer    :workflow_status, index: true
      t.integer    :business_type, index: true
      t.datetime   :expiration_date
      t.jsonb      :metadata, default: {}
      t.datetime   :discarded_at, index: true
      t.string     :permission_resource_name

      t.timestamps
    end

    add_index :storage_replicas, [ :campaign_id, :stored_file_id ], unique: true
    add_index :storage_replicas, [ :campaign_id, :status ]
    add_index :storage_replicas, [ :campaign_id, :promoted_at ]
    add_index :storage_replicas, :stored_file_id

    add_foreign_key :storage_replicas, :storage_campaigns, column: :campaign_id
    add_foreign_key :storage_replicas, :stored_files, column: :stored_file_id, on_delete: :cascade
  end
end
