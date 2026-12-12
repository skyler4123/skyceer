class CreatePurgeUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :purge_users, id: :uuid, default: -> { "uuidv7()" } do |t|
      # No foreign keys: the row is an opaque tombstone that survives the
      # user's hard delete (same precedent as consent_records.user_id).
      t.uuid       :user_id, null: false
      t.uuid       :company_id

      # --- Schedule ---
      t.integer    :grace_period_days, null: false, default: 30
      t.datetime   :requested_at, null: false
      t.datetime   :purge_at, null: false
      t.integer    :status, null: false, default: 0

      # --- Worker bookkeeping ---
      t.integer    :attempts, null: false, default: 0
      t.datetime   :next_attempt_at
      t.datetime   :locked_at
      t.datetime   :reminder_sent_at
      t.datetime   :completed_at
      t.datetime   :cancelled_at
      t.text       :last_error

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

    add_index :purge_users, [ :status, :purge_at ]
    add_index :purge_users, :user_id,
              unique: true,
              where: "status IN (0, 1)",
              name: "index_purge_users_one_active_per_user"
  end
end
