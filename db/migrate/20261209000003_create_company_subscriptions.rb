class CreateCompanySubscriptions < ActiveRecord::Migration[8.1]
  def change
    add_column :company_wallets, :subscription_credit_balance, :bigint, default: 0, null: false

    add_column :company_orders, :kind, :integer, default: 0, null: false
    add_column :company_orders, :plan_code, :integer
    add_column :company_orders, :duration_days, :integer
    add_column :company_orders, :discount_basis_points, :integer
    add_column :company_orders, :base_money_amount_cents, :bigint
    add_column :company_orders, :base_credit_amount, :bigint

    create_table :company_subscriptions, id: :uuid, default: -> { "uuidv7()" } do |t|
      t.uuid :company_id, null: false
      t.uuid :company_order_id, null: false
      t.uuid :renewed_from_id
      t.integer :plan_code, null: false
      t.integer :duration_days, null: false
      t.bigint :base_money_amount_cents, null: false
      t.bigint :money_amount_cents, null: false
      t.bigint :base_credit_amount, null: false
      t.bigint :credit_amount, null: false
      t.integer :discount_basis_points, null: false, default: 0
      t.integer :currency, null: false
      t.integer :country, null: false
      t.datetime :starts_at, null: false
      t.datetime :expiration_date, null: false
      t.datetime :activated_at
      t.datetime :expired_at
      t.boolean :auto_renew, null: false, default: false
      t.integer :status, null: false, default: 0
      t.bigint :credits_expired, null: false, default: 0
      t.string :external_id
      t.integer :lifecycle_status
      t.integer :workflow_status
      t.integer :business_type
      t.jsonb :metadata, default: {}, null: false
      t.datetime :discarded_at
      t.string :permission_resource_name
      t.timestamps
    end

    add_index :company_subscriptions, :company_id
    add_index :company_subscriptions, [ :company_id, :starts_at ]
    add_index :company_subscriptions, [ :company_id, :status ]
    add_index :company_subscriptions, :expiration_date
    add_index :company_subscriptions, :company_order_id, unique: true
    add_index :company_subscriptions, :renewed_from_id
    add_index :company_subscriptions, :external_id
    add_index :company_subscriptions, :discarded_at
    add_index :company_subscriptions, :company_id, unique: true,
      where: "status = 2 AND discarded_at IS NULL",
      name: "index_company_subscriptions_one_active_per_company"
  end
end
