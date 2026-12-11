class CreateOrderProductAppointments < ActiveRecord::Migration[8.0]
  def change
    create_table :order_product_appointments, id: :uuid, default: -> { "uuidv7()" } do |t|
      t.references :company, null: false, foreign_key: true, type: :uuid
      t.references :order, null: false, foreign_key: { to_table: :orders }, type: :uuid
      t.references :product, null: false, foreign_key: { to_table: :products }, type: :uuid
      t.references :stock, null: true, foreign_key: true, type: :uuid
      t.decimal :unit_price
      t.integer :quantity
      t.decimal :total_price
      t.string :name
      t.string :description
      t.string :code
      t.uuid :tax_code_id, null: true, index: true
      t.string :tax_name
      t.integer :tax_rate_bp, null: false, default: 0
      t.boolean :tax_inclusive, null: false, default: false
      t.bigint :taxable_cents, null: false, default: 0
      t.bigint :tax_cents, null: false, default: 0
      t.string :external_id, index: true
      t.integer :lifecycle_status, index: true
      t.integer :workflow_status, index: true
      t.integer :business_type, index: true
      t.datetime :expiration_date
      t.jsonb :metadata
      t.datetime :discarded_at, index: true
      t.string :permission_resource_name
      t.timestamps
    end
    add_index :order_product_appointments, [ :company_id, :order_id, :product_id ], name: "idx_order_product_appointments_triple"
  end
end
