# app/controllers/admin/purge_users_controller.rb
#
# Platform-staff monitoring and recovery for scheduled account purges
# (Shell-First). Global scope — there is NO current_company here;
# Admin::ApplicationController gates on platform staff. Scheduling a purge
# stays user-initiated only; this page can cancel, purge now, or retry rows
# the daily sweeper/worker already owns. See docs/PERSONAL_DATA_PROTECTION.md
# §5 "Delayed purge (PurgeX)".
#
# Serves Stimulus: Admin_PurgeUsers_IndexController
# Endpoints: GET /admin/purge_users(.json) — rows + status counts + pagination;
#            POST /admin/purge_users/:id/cancel(.json) — restore on behalf;
#            POST /admin/purge_users/:id/purge_now(.json) — claim + enqueue job;
#            POST /admin/purge_users/:id/retry(.json) — reset + claim + enqueue.
class Admin::PurgeUsersController < Admin::ApplicationController
  ACTIVE_STATUSES = %i[pending processing dead_letter].freeze

  def index
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json do
        scope = filtered_scope.includes(:user).order(purge_at: :asc, created_at: :desc)
        @pagy, @results = pagy(:offset, scope, jsonapi: true)
        render json: {
          purge_users: @results.map { |purge_user| format_purge_user(purge_user) },
          counts: status_counts,
          pagination: @pagy.data_hash
        }
      end
    end
  end

  def cancel
    purge_user = PurgeUser.find(params[:id])

    begin
      Users::AccountErasureService.restore(purge_user: purge_user)
    rescue Users::AccountErasureService::Error => e
      return render_unprocessable([ e.message ])
    end

    stamp_admin_action!(purge_user, "cancel")
    render json: { success: true, message: "Scheduled deletion cancelled. The user can sign in again." }
  end

  def purge_now
    purge_user = PurgeUser.find(params[:id])
    return render_unprocessable([ "Only a pending purge can be started now." ]) unless purge_user.status_pending?

    return render_unprocessable([ "This purge was already claimed by another run." ]) unless claim!(purge_user, status: :pending)

    stamp_admin_action!(purge_user, "purge_now")
    PurgeUserJob.perform_later(purge_user.id)
    render json: { success: true, message: "Purge queued. The account will be deleted by the background job." }
  end

  def retry
    purge_user = PurgeUser.find(params[:id])
    retryable = purge_user.status_dead_letter? || (purge_user.status_pending? && purge_user.attempts.positive?)
    return render_unprocessable([ "Only a failed purge can be retried." ]) unless retryable

    claimed = PurgeUser.where(id: purge_user.id, status: purge_user.status)
                       .update_all(status: :processing, attempts: 0, next_attempt_at: nil, locked_at: Time.current, updated_at: Time.current)
    return render_unprocessable([ "This purge was already claimed by another run." ]) unless claimed == 1

    stamp_admin_action!(purge_user, "retry")
    PurgeUserJob.perform_later(purge_user.id)
    render json: { success: true, message: "Purge retry queued." }
  end

  private
    def filtered_scope
      case params[:status]
      when "pending", "processing", "completed", "cancelled", "dead_letter"
        PurgeUser.where(status: params[:status])
      when "all"
        PurgeUser.all
      else
        PurgeUser.where(status: ACTIVE_STATUSES.map { |name| PURGE_USER_STATUSES[name] })
      end
    end

    def status_counts
      PURGE_USER_STATUSES.keys.to_h { |name| [ name.to_s, PurgeUser.where(status: name).count ] }
    end

    def format_purge_user(purge_user)
      user = purge_user.user
      {
        id: purge_user.id,
        user_id: purge_user.user_id,
        user_email: user&.email,
        user_name: user&.name,
        user_role: user&.system_role,
        company_names: company_names_for(purge_user),
        status: purge_user.status,
        grace_period_days: purge_user.grace_period_days,
        requested_at: purge_user.requested_at&.iso8601,
        purge_at: purge_user.purge_at&.iso8601,
        attempts: purge_user.attempts,
        next_attempt_at: purge_user.next_attempt_at&.iso8601,
        reminder_sent_at: purge_user.reminder_sent_at&.iso8601,
        completed_at: purge_user.completed_at&.iso8601,
        cancelled_at: purge_user.cancelled_at&.iso8601,
        last_error: purge_user.last_error,
        created_at: purge_user.created_at&.iso8601
      }
    end

    def company_names_for(purge_user)
      ids = ([ purge_user.company_id ] + Array(purge_user.metadata["company_ids"])).compact.uniq
      return [] if ids.empty?

      Company.where(id: ids).order(:name).pluck(:name)
    end

    def claim!(purge_user, status:)
      claimed = PurgeUser.where(id: purge_user.id, status: status)
                         .update_all(status: :processing, locked_at: Time.current, updated_at: Time.current)
      claimed == 1
    end

    def stamp_admin_action!(purge_user, action)
      actions = Array(purge_user.metadata["admin_actions"]) + [ {
        "action" => action,
        "admin_user_id" => current_user.id,
        "at" => Time.current.iso8601
      } ]
      purge_user.update!(metadata: purge_user.metadata.merge("admin_actions" => actions))
    end

    def render_unprocessable(errors)
      render json: { errors: errors }, status: :unprocessable_content
    end
end
