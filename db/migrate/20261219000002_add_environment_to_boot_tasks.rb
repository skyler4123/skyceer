class AddEnvironmentToBootTasks < ActiveRecord::Migration[8.1]
  # One row per (name, environment) replica: the same task name may exist
  # once per Rails environment (e.g. development and production), even when
  # environments share a database. Existing rows are backfilled with the
  # environment of the database being migrated.
  def up
    add_column :boot_tasks, :environment, :string
    execute "UPDATE boot_tasks SET environment = #{connection.quote(Rails.env.to_s)}"
    change_column_null :boot_tasks, :environment, false

    remove_index :boot_tasks, :name
    add_index :boot_tasks, [ :name, :environment ], unique: true
  end

  def down
    remove_index :boot_tasks, [ :name, :environment ]
    add_index :boot_tasks, :name, unique: true
    remove_column :boot_tasks, :environment
  end
end
