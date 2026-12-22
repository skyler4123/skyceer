class CreateSystemReferralAppointments < ActiveRecord::Migration[8.1]
  def change
    # The referrer<->referred edge. Like CompanyCompanyAppointment it spans
    # tenants, so it deliberately has NO company_id — credits land in each
    # user's referral pool, never directly in a wallet.
    create_table :system_referral_appointments, id: :uuid, default: -> { "uuidv7()" } do |t|
      t.references :system_referral, type: :uuid, foreign_key: true, null: false, index: false
      t.references :referrer_user, type: :uuid, foreign_key: { to_table: :users }, null: false, index: false
      t.references :referred_user, type: :uuid, foreign_key: { to_table: :users }, null: false, index: false
      t.bigint     :referrer_credits, null: false
      t.bigint     :referred_credits, null: false
      t.datetime   :granted_at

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

    add_index :system_referral_appointments, :system_referral_id
    add_index :system_referral_appointments, :referrer_user_id
    add_index :system_referral_appointments, :referred_user_id, unique: true
    add_index :system_referral_appointments, :granted_at,
              where: "granted_at IS NULL", name: "index_system_referral_appointments_pending"
  end
end
