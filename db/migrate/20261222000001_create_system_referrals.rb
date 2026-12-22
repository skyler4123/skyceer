class CreateSystemReferrals < ActiveRecord::Migration[8.1]
  def change
    # System referral lives above tenancy (no company_id): the row is the
    # user's immutable share code plus their referral credit pool.
    create_table :system_referrals, id: :uuid, default: -> { "uuidv7()" } do |t|
      t.references :user, type: :uuid, foreign_key: true, null: false, index: false
      t.string     :code, null: false
      t.bigint     :available_credits, null: false, default: 0
      t.bigint     :earned_credits, null: false, default: 0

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

    add_index :system_referrals, :user_id, unique: true
    add_index :system_referrals, :code, unique: true
  end
end
