# frozen_string_literal: true

# User keeps only the credential identity (email). Personal profile data
# (name, phone, photo) belongs to the tenant-side Employee record — see
# docs/PERSONAL_DATA_PROTECTION.md and docs/superpowers/plans/2026-12-17-remove-personal-columns-from-user.md.
# Pre-release: no backfill; databases are dropped and reseeded.
class RemovePersonalColumnsFromUsers < ActiveRecord::Migration[8.1]
  def change
    remove_column :users, :username, :string
    remove_column :users, :name, :string
    remove_column :users, :first_name, :string
    remove_column :users, :last_name, :string
    remove_column :users, :avatar, :string
    remove_column :users, :phone_number, :string
    remove_column :users, :country, :integer
  end
end
