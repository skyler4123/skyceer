class CreateSystemReferralAllocations < ActiveRecord::Migration[8.1]
  def change
    # Append-only ledger of referral-pool -> company wallet movements.
    # company_id here is the destination wallet's company (validated to be
    # owned by the referral's user), not a tenancy scope for the row itself.
    create_table :system_referral_allocations, id: :uuid, default: -> { "uuidv7()" } do |t|
      t.references :system_referral, type: :uuid, foreign_key: true, null: false
      t.references :company, type: :uuid, foreign_key: true, null: false
      t.bigint     :credits, null: false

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

    add_index :system_referral_allocations, [ :system_referral_id, :created_at ]
  end
end
