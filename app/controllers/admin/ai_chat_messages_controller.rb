# frozen_string_literal: true

# Admin-only log of the questions employees ask the in-product AI assistant.
# Global scope — there is NO current_company here; Admin::ApplicationController
# gates on platform staff. Companies never see this data.
#
# Serves Stimulus: Admin_AiChatMessages_IndexController (list, stats, filters,
#                  opens the triage modal),
#                  Admin_AiChatMessages_TriageModalController (PATCH triage)
# Endpoints: GET /admin/ai_chat_messages(.json),
#            PATCH /admin/ai_chat_messages/:id(.json)
# Docs: docs/AI_CHAT.md
class Admin::AiChatMessagesController < Admin::ApplicationController
  SEARCH_MAX_IDS = 1_000
  LABEL_FILTER_LIMIT = 50

  rescue_from Meilisearch::Error do |error|
    Rails.logger.error("[Admin::AiChatMessagesController] Meilisearch: #{error.message}")
    render json: { errors: [ "Search is temporarily unavailable. Please try again." ] },
      status: :service_unavailable
  end

  def index
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json do
        error = filter_error
        return render json: { errors: [ error ] }, status: :unprocessable_content if error

        @pagy, rows = pagy(:offset, filtered_scope, jsonapi: true)

        render json: {
          ai_chat_messages: rows.map { |message| serialize(message) },
          pagination: @pagy.data_hash,
          filters: filter_options,
          stats: stats
        }
      end
    end
  end

  def update
    return render json: { errors: [ "ai_chat_message is required" ] }, status: :unprocessable_content if invalid_update_payload?
    return render json: { errors: [ "unknown status" ] }, status: :unprocessable_content if invalid_update_status?

    message = AiChatMessage.find(params[:id])
    message.assign_attributes(update_params)
    begin
      message.reviewed_by = Employees::CreateSystemEmployeeService.call(user: current_user)
    rescue Employees::Error => e
      return render json: { errors: [ e.message ] }, status: :unprocessable_content
    end
    message.reviewed_at = Time.current

    if message.save
      render json: { message: "Question updated.", ai_chat_message: serialize(message) }
    else
      render json: { errors: message.errors.full_messages }, status: :unprocessable_content
    end
  end

  private

  def update_params
    params[:ai_chat_message].permit(:triage_status, :notes, labels: [])
  end

  def invalid_update_payload?
    !params[:ai_chat_message].respond_to?(:permit)
  end

  def invalid_update_status?
    status = params.dig(:ai_chat_message, :triage_status)
    status.present? && !AiChatMessage.triage_statuses.key?(status.to_s)
  end

  def filtered_scope
    scope = AiChatMessage.includes(:company, :employee, :reviewed_by).order(created_at: :desc)
    scope = scope.where(company_id: params[:company_id]) if params[:company_id].present?
    scope = scope.where(triage_status: params[:triage_status]) if params[:triage_status].present?
    scope = scope.where(language: params[:language]) if params[:language].present?
    if params[:label].present?
      scope = scope.where("labels @> ?::jsonb", [ AiChatMessage.normalize_label(params[:label]) ].to_json)
    end
    scope = scope.where(created_at: parsed_from.beginning_of_day..) if parsed_from
    scope = scope.where(created_at: ..parsed_to.end_of_day) if parsed_to

    search_scope(scope)
  end

  def search_scope(scope)
    query = params[:q].to_s.strip
    return scope if query.blank?

    ids = AiChatMessage.ms_raw_search(query, hits_per_page: SEARCH_MAX_IDS)
      .fetch("hits", [])
      .map { |hit| hit["id"] }
    scope.where(id: ids)
  end

  def filter_error
    if params[:triage_status].present? && !AiChatMessage.triage_statuses.key?(params[:triage_status].to_s)
      return "unknown status filter"
    end
    if params[:language].present? && !PUBLISHED_LOCALES.map(&:to_s).include?(params[:language].to_s)
      return "unknown language filter"
    end
    if params[:company_id].present? && !Company.exists?(id: params[:company_id])
      return "unknown company filter"
    end
    return "invalid from date" if params[:from].present? && parsed_from.nil?
    return "invalid to date" if params[:to].present? && parsed_to.nil?

    nil
  end

  def parsed_from
    @parsed_from ||= parse_date(params[:from])
  end

  def parsed_to
    @parsed_to ||= parse_date(params[:to])
  end

  def parse_date(value)
    return nil if value.blank?

    Date.parse(value.to_s)
  rescue Date::Error
    nil
  end

  def filter_options
    {
      companies: AiChatMessage.joins(:company).distinct.order("companies.name")
        .pluck("companies.id", "companies.name")
        .map { |id, name| { value: id, name: name } },
      statuses: AiChatMessage.triage_statuses.keys.map do |status|
        { value: status, name: status.humanize }
      end,
      labels: AiChatMessage.label_counts(limit: LABEL_FILTER_LIMIT).map { |entry| entry[:label] },
      languages: PUBLISHED_LOCALES.map do |locale|
        { value: locale.to_s, name: locale.to_s == "vi" ? "Vietnamese" : "English" }
      end
    }
  end

  def stats
    {
      total: AiChatMessage.count,
      unreviewed: AiChatMessage.triage_status_unreviewed.count,
      last_7_days: AiChatMessage.where(created_at: 7.days.ago..).count,
      top_labels: AiChatMessage.label_counts(limit: 8)
    }
  end

  def serialize(message)
    {
      id: message.id,
      content: message.content,
      language: message.language,
      role: message.role,
      triage_status: message.triage_status,
      labels: message.labels,
      notes: message.notes,
      conversation_id: message.conversation_id,
      company_name: message.company_name.presence || message.company&.name,
      employee_name: message.employee_name.presence || message.employee&.name,
      company: message.company && { id: message.company.id, name: message.company.name },
      employee: message.employee && { id: message.employee.id, name: message.employee.name },
      reviewed_by: message.reviewed_by && {
        id: message.reviewed_by.id,
        name: message.reviewed_by.name.presence || message.reviewed_by.email.presence
      },
      reviewed_at: message.reviewed_at,
      created_at: message.created_at
    }
  end
end
