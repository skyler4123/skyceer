class PurgeUserJob < ApplicationJob
  queue_as :default

  MAX_ATTEMPTS = 5
  BACKOFF_HOURS = [ 1, 6, 24, 24, 24 ].freeze

  def perform(purge_user_id)
    purge_user = PurgeUser.find_by(id: purge_user_id)
    return if purge_user.nil? || purge_user.status_completed? || purge_user.status_cancelled?

    Users::AccountErasureService.purge(purge_user: purge_user)
  rescue StandardError => e
    record_failure(purge_user, e)
  end

  private
    def record_failure(purge_user, error)
      return unless purge_user

      attempts = purge_user.attempts + 1
      attrs = {
        attempts: attempts,
        last_error: "#{error.class}: #{error.message}".truncate(500),
        locked_at: nil
      }

      if attempts >= MAX_ATTEMPTS
        attrs[:status] = :dead_letter
        attrs[:next_attempt_at] = nil
      else
        attrs[:status] = :pending
        attrs[:next_attempt_at] = BACKOFF_HOURS.fetch(attempts - 1, 24).hours.from_now
      end

      purge_user.update!(attrs)
      Rails.logger.error("[PurgeUserJob] purge_user=#{purge_user.id} attempt=#{attempts} failed: #{error.class}: #{error.message}")
    end
end
