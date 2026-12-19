class CreateBootTasks < ActiveRecord::Migration[8.1]
  def change
    create_table :boot_tasks, id: :uuid, default: -> { "uuidv7()" } do |t|
      # Infra ledger (no company/user FK, no personal data): one row per
      # (name, environment) replica of a registered one-off boot block.
      # The first web instance to boot claims the name (status=running,
      # instance_id stamped); every later boot skips it.
      # See docs/BOOT_TASKS.md.
      t.string   :name, null: false
      t.string   :environment, null: false
      t.integer  :status, null: false, default: 0
      t.string   :instance_id
      t.integer  :attempts, null: false, default: 0
      t.datetime :started_at
      t.datetime :finished_at
      t.text     :last_error

      # --- System Fields ---
      t.integer  :lifecycle_status, index: true
      t.integer  :workflow_status, index: true
      t.integer  :business_type, index: true
      t.datetime :expiration_date
      t.jsonb    :metadata, default: {}
      t.datetime :discarded_at, index: true
      t.string   :permission_resource_name

      t.timestamps
    end

    add_index :boot_tasks, [ :name, :environment ], unique: true
  end
end
