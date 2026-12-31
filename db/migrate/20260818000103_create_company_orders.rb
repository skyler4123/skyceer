# frozen_string_literal: true

class CreateCompanyOrders < ActiveRecord::Migration[8.0]
  def change
    create_table :company_orders, id: :uuid, default: -> { "uuidv7()" } do |t|
      t.references :company, null: false, foreign_key: true, type: :uuid
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.bigint :money_amount_cents, null: false
      t.bigint :credit_amount, null: false
      t.integer :currency, null: false
      t.integer :kind, null: false, default: 0
      t.integer :plan_code
      t.integer :duration_days
      t.integer :discount_basis_points
      t.bigint :base_money_amount_cents
      t.bigint :base_credit_amount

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

    add_index :company_orders, [ :company_id, :created_at ]
  end
end
