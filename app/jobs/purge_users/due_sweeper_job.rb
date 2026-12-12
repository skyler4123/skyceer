module PurgeUsers
  # Claims due PurgeUser rows for the per-record purge worker and sends the
  # 7-days-left reminder exactly once. Mirrors PromoCampaigns::DueSweeperJob:
  # guarded status flips so overlapping runs cannot double-claim a row, and
  # stale processing rows (killed mid-run) are reset for the next sweep.
  class DueSweeperJob < ApplicationJob
    queue_as :default

    CLAIM_BATCH_SIZE = 100
    STALE_PROCESSING_AFTER = 1.hour
    REMINDER_WINDOW = 7.days

    def perform
      reset_stale_processing!
      send_due_reminders!
      claim_due_rows!
    end

    private
      def reset_stale_processing!
        PurgeUser.where(status: :processing)
                 .where("locked_at < ?", STALE_PROCESSING_AFTER.ago)
                 .find_each do |purge_user|
          purge_user.update!(status: :pending, locked_at: nil)
        end
      end

      def send_due_reminders!
        PurgeUser.active
                 .where(reminder_sent_at: nil)
                 .where("purge_at > ? AND purge_at <= ?", Time.current, REMINDER_WINDOW.from_now)
                 .find_each do |purge_user|
          claimed = PurgeUser.where(id: purge_user.id, reminder_sent_at: nil)
                             .update_all(reminder_sent_at: Time.current, updated_at: Time.current)
          UserMailer.with(purge_user: purge_user).account_deletion_reminder.deliver_later if claimed == 1
        end
      end

      def claim_due_rows!
        now = Time.current
        PurgeUser.due.order(:purge_at).limit(CLAIM_BATCH_SIZE).each do |purge_user|
          claimed = PurgeUser.where(id: purge_user.id, status: :pending)
                             .update_all(status: :processing, locked_at: now, updated_at: now)
          PurgeUserJob.perform_later(purge_user.id) if claimed == 1
        end
      end
  end
end
