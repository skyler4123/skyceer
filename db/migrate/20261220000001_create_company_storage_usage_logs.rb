# frozen_string_literal: true

class CreateCompanyStorageUsageLogs < ActiveRecord::Migration[8.0]
  def change
    create_table :company_storage_usage_logs, id: :uuid, default: -> { "uuidv7()" } do |t|
      t.references :company, null: false, foreign_key: true, type: :uuid
      t.date :usage_date, null: false
      t.integer :scan_index, null: false, default: 0
      t.datetime :scanned_at, null: false

      t.bigint :total_bytes, null: false, default: 0
      t.bigint :free_tier_bytes, null: false, default: 0
      t.bigint :excess_bytes, null: false, default: 0
      t.integer :credits_per_gb_per_day, null: false, default: 0
      t.integer :scans_per_day, null: false, default: 1
      t.bigint :credits_due, null: false, default: 0
      t.bigint :credits_charged, null: false, default: 0

      t.string :external_id, index: true
      t.integer :lifecycle_status
      t.integer :workflow_status
      t.integer :business_type
      t.datetime :expiration_date
      t.jsonb :metadata, null: false, default: {}
      t.datetime :discarded_at, index: true
      t.string :permission_resource_name

      t.timestamps
    end

    add_index :company_storage_usage_logs, [ :company_id, :usage_date, :scan_index ], unique: true,
      name: "index_company_storage_usage_logs_on_company_date_slot"
  end
end
