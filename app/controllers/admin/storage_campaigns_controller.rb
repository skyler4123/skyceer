# app/controllers/admin/storage_campaigns_controller.rb
#
# Storage migration observation (Shell-First). Global scope — there is NO
# current_company here; Admin::ApplicationController gates on platform staff.
# Observation + lifecycle control (Shell-First): create/start/pause/verify/
# audit/promote/purge/rollback/cancel are thin POSTs over the guarded model
# transitions and background jobs (docs/STORAGE.md §10); destructive steps
# require an inline two-step confirmation in the UI and every action stamps
# an admin_actions audit entry (same pattern as Admin::PurgeUsersController).
# It never shows filenames, blob keys, endpoints, or credentials —
# failed copies identify the file by StoredFile id + company name only.
#
# Serves Stimulus: Admin_StorageCampaigns_IndexController (provider card, create panel, active campaign progress/actions, failed copies, history)
# Endpoints: GET /admin/storage_campaigns(.json),
#            POST /admin/storage_campaigns(.json) — create pending campaign,
#            POST /admin/storage_campaigns/:id/{start,pause,resume,retry_failed,
#              begin_verification,audit,begin_promotion,promote,mark_promoted,
#              purge_old,rollback,cancel}(.json)
# Docs: docs/STORAGE.md §10
class Admin::StorageCampaignsController < Admin::ApplicationController
  FAILED_LIMIT = 20
  HISTORY_LIMIT = 10

  def index
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json { render json: status_payload }
    end
  end

  # Source is derived from the running default service, never the client.
  def create
    campaign = StorageCampaign.new(
      source_service: StorageCampaign.configured_default_service,
      target_service: campaign_params[:target_service]
    )
    campaign.save!
    stamp_admin_action!(campaign, "create")
    render json: { success: true, message: "Storage campaign created (pending). Start it when the deployment switch matches the target." }
  rescue ActiveRecord::RecordInvalid => e
    render_unprocessable(e.record.errors.full_messages)
  end

  def start
    run_action("start", "Campaign started. New files now dual-write to the target and the backfill sweeper is running.")
  end

  def pause
    run_action("pause", "Campaign paused. Copying stops at the next job boundary; reads are unaffected.")
  end

  def resume
    run_action("resume", "Campaign resumed.")
  end

  def retry_failed
    campaign = StorageCampaign.find(params[:id])
    count = campaign.reset_failed_replicas!
    stamp_admin_action!(campaign, "retry_failed")
    render json: { success: true, message: "#{count} failed #{'copy'.pluralize(count)} queued for retry." }
  rescue StorageCampaign::InvalidTransition => e
    render_unprocessable([ e.message ])
  end

  def begin_verification
    run_action("begin_verification", "Campaign moved to verification.")
  end

  def audit
    campaign = StorageCampaign.find(params[:id])
    return render_unprocessable([ "Audit can only run while verifying (currently #{campaign.status})." ]) unless campaign.status_verifying?

    stamp_admin_action!(campaign, "audit")
    StorageCampaigns::AuditJob.perform_later(campaign.id)
    render json: { success: true, message: "Audit queued. Watch the counts, then begin promotion when it is clean." }
  end

  def begin_promotion
    run_action("begin_promotion", "Campaign ready to promote. Run the promotion flip next.")
  end

  def promote
    campaign = StorageCampaign.find(params[:id])
    return render_unprocessable([ "Promotion can only run while promoting (currently #{campaign.status})." ]) unless campaign.status_promoting?

    stamp_admin_action!(campaign, "promote")
    StorageCampaigns::PromoteJob.perform_later(campaign.id)
    render json: { success: true, message: "Promotion queued. Existing files flip to the target in batches." }
  end

  def mark_promoted
    run_action("mark_promoted", "Promotion confirmed. The target now serves reads; old copies are kept until purge.")
  end

  def purge_old
    campaign = StorageCampaign.find(params[:id])
    return render_unprocessable([ "Old copies can only be purged while soaking (currently #{campaign.status})." ]) unless campaign.status_soaking?

    stamp_admin_action!(campaign, "purge_old")
    StorageCampaigns::PurgeJob.perform_later(campaign.id)
    render json: { success: true, message: "Old-copy purge queued. Rollback is no longer possible once it finishes." }
  end

  def rollback
    campaign = StorageCampaign.find(params[:id])
    return render_unprocessable([ "Rollback is only available while soaking (currently #{campaign.status})." ]) unless campaign.status_soaking?

    stamp_admin_action!(campaign, "rollback")
    StorageCampaigns::RollbackJob.perform_later(campaign.id)
    render json: { success: true, message: "Rollback queued. Files flip back to the source in batches." }
  end

  def cancel
    run_action("cancel", "Campaign cancelled. Target copies are being deleted; the source is unchanged.")
  end

  private

  def campaign_params
    params.require(:storage_campaign).permit(:target_service)
  end

  # Model-method actions whose guards raise InvalidTransition; the message
  # is the whole point of the 422 toast, so pass it through verbatim.
  def run_action(action, message)
    campaign = StorageCampaign.find(params[:id])
    campaign.public_send("#{action}!")
    stamp_admin_action!(campaign, action)
    render json: { success: true, message: message }
  rescue StorageCampaign::InvalidTransition => e
    render_unprocessable([ e.message ])
  end

  def stamp_admin_action!(campaign, action)
    actions = Array(campaign.metadata["admin_actions"]) + [ {
      "action" => action,
      "admin_user_id" => current_user.id,
      "at" => Time.current.iso8601
    } ]
    campaign.update!(metadata: campaign.metadata.merge("admin_actions" => actions))
  end

  def render_unprocessable(errors)
    render json: { errors: errors }, status: :unprocessable_content
  end

  def status_payload
    active = StorageCampaign.active_campaign
    {
      current_service: StorageCampaign.configured_default_service,
      current_service_type: service_type(StorageCampaign.configured_default_service),
      sync_switch: {
        enabled: SYNC_TARGET_STORAGE_ENABLE == true,
        target: TARGET_STORAGE.to_s.presence
      },
      services: configured_services,
      active_campaign: active ? campaign_summary(active, include_failed: true) : nil,
      campaigns: StorageCampaign.order(created_at: :desc).limit(HISTORY_LIMIT).map { |campaign| campaign_summary(campaign) }
    }
  end

  def configured_services
    configurations = Rails.application.config.active_storage.service_configurations || {}
    configurations.keys.map do |name|
      { name: name.to_s, type: service_type(name) }
    end
  end

  # Name the service by storage-shape only (S3/Disk/Mirror) — never endpoint,
  # bucket, or credentials.
  def service_type(name)
    case ActiveStorage::Blob.services.fetch(name).class.name
    when /S3Service/ then "S3"
    when /DiskService/ then "Disk"
    when /MirrorService/ then "Mirror"
    else "Custom"
    end
  rescue StandardError
    "Unknown"
  end

  def campaign_summary(campaign, include_failed: false)
    counts = campaign.replica_counts
    summary = {
      id: campaign.id,
      source_service: campaign.source_service,
      target_service: campaign.target_service,
      status: campaign.status.to_s,
      paused: campaign.paused?,
      snapshot_total_files: campaign.snapshot_total_files,
      snapshot_total_bytes: campaign.snapshot_total_bytes,
      copied_files: campaign.copied_files,
      copied_bytes: campaign.copied_bytes,
      progress_files_percent: campaign.progress_files_percent,
      progress_bytes_percent: campaign.progress_bytes_percent,
      counts: counts.transform_keys(&:to_s),
      sync_enabled_for_target: campaign.sync_enabled_for_target?,
      audit_mismatch_count: campaign.audit_mismatch_count,
      audited_at: timestamp(campaign.audited_at),
      started_at: timestamp(campaign.started_at),
      promoted_at: timestamp(campaign.promoted_at),
      completed_at: timestamp(campaign.completed_at),
      created_at: timestamp(campaign.created_at)
    }
    summary[:failed_recent] = failed_recent(campaign) if include_failed
    summary
  end

  def failed_recent(campaign)
    campaign.replicas.where(status: :failed).order(last_attempt_at: :desc).limit(FAILED_LIMIT)
            .includes(stored_file: :company)
            .map do |replica|
      {
        id: replica.id,
        stored_file_id: replica.stored_file_id,
        company_name: replica.stored_file&.company&.name,
        byte_size: replica.byte_size,
        attempts: replica.attempts,
        last_error: replica.last_error,
        last_attempt_at: timestamp(replica.last_attempt_at)
      }
    end
  end

  def timestamp(value)
    value&.iso8601
  end
end
