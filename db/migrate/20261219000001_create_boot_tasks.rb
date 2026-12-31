class CreateBootTasks < ActiveRecord::Migration[8.1]
  def change
    create_table :boot_tasks, id: :uuid, default: -> { "uuidv7()" } do |t|
      # Infra ledger (no company/user FK, no personal data): one row per
      # registered one-off boot block name. The first web instance to boot
      # claims the name (status=running, instance_id stamped); every later
      # boot skips it. See docs/BOOT_TASKS.md.
      t.string   :name, null: false
      t.integer  :status, null: false, default: 0
      t.string   :instance_id
      t.integer  :attempts, null: false, default: 0
      t.datetime :started_at
      t.datetime :finished_at
      t.text     :last_error
      # One row per (name, environment) replica: the same task name may exist
      # once per Rails environment, even when environments share a database.
      t.string   :environment, null: false
      # Per-task runner fleet: web (0, Puma boot only), job (1, standalone
      # bin/jobs boot only), or any (2, first eligible boot). Values mirror
      # BOOT_TASK_RUNNERS in config/initializers/constants.rb.
      t.integer  :runner_type, null: false, default: 0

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
