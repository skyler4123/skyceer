class AddRunnerTypeToBootTasks < ActiveRecord::Migration[8.1]
  # Per-task runner fleet: web (0, Puma boot only — the only behaviour that
  # existed before this column, so existing rows backfill to it), job (1,
  # standalone bin/jobs boot only), or any (2, first eligible boot of either
  # fleet claims the name). Values mirror BOOT_TASK_RUNNERS in
  # config/initializers/constants.rb. See docs/BOOT_TASKS.md.
  def change
    add_column :boot_tasks, :runner_type, :integer, null: false, default: 0
  end
end
