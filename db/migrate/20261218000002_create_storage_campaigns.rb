# frozen_string_literal: true

# One storage-provider migration (see docs/STORAGE.md §10): copies every
# StoredFile original from source_service to target_service in throttled
# background batches (storage_replicas), then promotes the target by flipping
# active_storage_blobs.service_name. Only one campaign may be active at a
# time; the partial unique index enforces it below the model validation.
class CreateStorageCampaigns < ActiveRecord::Migration[8.1]
  def change
    create_table :storage_campaigns, id: :uuid, default: -> { "uuidv7()" } do |t|
      t.string   :source_service, null: false
      t.string   :target_service, null: false
      t.integer  :status, null: false, default: 0
      t.datetime :paused_at
      t.uuid     :last_swept_stored_file_id
      t.bigint   :snapshot_total_files, null: false, default: 0
      t.bigint   :snapshot_total_bytes, null: false, default: 0
      t.bigint   :audit_checked_count, null: false, default: 0
      t.integer  :audit_mismatch_count, null: false, default: 0
      t.datetime :audited_at
      t.datetime :started_at
      t.datetime :promoted_at
      t.datetime :completed_at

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

    add_index :storage_campaigns, :status
    # Status ints 0..4 = pending/backfilling/verifying/promoting/soaking
    # (STORAGE_CAMPAIGN_ACTIVE_STATUSES in config/initializers/constants.rb).
    add_index :storage_campaigns, :status, unique: true,
              where: "status IN (0, 1, 2, 3, 4)",
              name: "index_storage_campaigns_one_active"
  end
end
