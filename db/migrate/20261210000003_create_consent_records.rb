class CreateConsentRecords < ActiveRecord::Migration[8.1]
  def change
    create_table :consent_records, id: :uuid, default: -> { "uuidv7()" } do |t|
      t.uuid :user_id, null: false
      t.uuid :company_id
      t.string :policy_key, null: false
      t.string :policy_version, null: false
      t.string :locale, null: false, default: "en"
      t.integer :action, null: false, default: 0
      t.string :source, null: false, default: "web"
      t.string :idempotency_key

      t.timestamps
    end

    add_index :consent_records, :user_id
    add_index :consent_records, :company_id
    add_index :consent_records, [ :user_id, :policy_key, :created_at ]
    add_index :consent_records, :idempotency_key, unique: true,
      where: "idempotency_key IS NOT NULL", name: "index_consent_records_idempotency"
    add_foreign_key :consent_records, :users
    add_foreign_key :consent_records, :companies
  end
end
