# frozen_string_literal: true

# Admin-only conversation view of the AI assistant question log. Global
# scope — there is NO current_company here; Admin::ApplicationController
# gates on platform staff. Companies never see this data. Only user
# questions are stored (assistant answers are never recorded), and there
# is deliberately no text search: question content is not indexed.
#
# Serves Stimulus: Admin_AiChatConversations_IndexController (list, stats,
#                  filters, opens the triage modal),
#                  Admin_AiChatConversations_ShowController (one
#                  conversation + its messages, opens the triage modal),
#                  Admin_AiChatConversations_TriageModalController (PATCH triage)
# Endpoints: GET   /admin/ai_chat_conversations(.json),
#            GET   /admin/ai_chat_conversations/:id(.json),
#            PATCH /admin/ai_chat_conversations/:id(.json)
# Docs: docs/AI_CHAT.md
class Admin::AiChatConversationsController < Admin::ApplicationController
  LABEL_FILTER_LIMIT = 50

  def index
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json do
        error = filter_error
        return render json: { errors: [ error ] }, status: :unprocessable_content if error

        @pagy, rows = pagy(:offset, filtered_scope, jsonapi: true)

        render json: {
          ai_chat_conversations: serialize_rows(rows),
          pagination: @pagy.data_hash,
          filters: filter_options,
          stats: stats
        }
      end
    end
  end

  def show
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json do
        row = AiChatConversation.includes(:company, :employee, :reviewed_by).find(params[:id])
        messages = row.ai_chat_messages.to_a

        render json: {
          ai_chat_conversation: serialize(row, first_question: messages.first&.content, message_count: messages.size),
          messages: messages.map { |message| serialize_message(message) }
        }
      end
    end
  end

  def update
    return render json: { errors: [ "ai_chat_conversation is required" ] }, status: :unprocessable_content if invalid_update_payload?
    return render json: { errors: [ "unknown status" ] }, status: :unprocessable_content if invalid_update_status?

    conversation = AiChatConversation.find(params[:id])
    conversation.assign_attributes(update_params)
    begin
      conversation.reviewed_by = Employees::CreateSystemEmployeeService.call(user: current_user)
    rescue Employees::Error => e
      return render json: { errors: [ e.message ] }, status: :unprocessable_content
    end
    conversation.reviewed_at = Time.current

    if conversation.save
      render json: { message: "Conversation updated.", ai_chat_conversation: serialize(conversation, first_question: conversation.ai_chat_messages.first&.content) }
    else
      render json: { errors: conversation.errors.full_messages }, status: :unprocessable_content
    end
  end

  private

  def update_params
    params[:ai_chat_conversation].permit(:triage_status, :notes, labels: [])
  end

  def invalid_update_payload?
    !params[:ai_chat_conversation].respond_to?(:permit)
  end

  def invalid_update_status?
    status = params.dig(:ai_chat_conversation, :triage_status)
    status.present? && !AiChatConversation.triage_statuses.key?(status.to_s)
  end

  def filtered_scope
    scope = AiChatConversation
      .with_ai_chat_messages
      .includes(:company, :employee, :reviewed_by)
      .order(Arel.sql("ai_chat_conversations.last_message_at DESC NULLS LAST, ai_chat_conversations.created_at DESC"))
    scope = scope.where(company_id: params[:company_id]) if params[:company_id].present?
    scope = scope.where(triage_status: params[:triage_status]) if params[:triage_status].present?
    scope = scope.where("labels @> ?::jsonb", [ AiChatConversation.normalize_label(params[:label]) ].to_json) if params[:label].present?
    scope = scope.where(language: params[:language]) if params[:language].present?
    scope = scope.where(created_at: parsed_from.beginning_of_day..) if parsed_from
    scope = scope.where(created_at: ..parsed_to.end_of_day) if parsed_to
    scope
  end

  def filter_error
    if params[:triage_status].present? && !AiChatConversation.triage_statuses.key?(params[:triage_status])
      return "unknown status filter"
    end
    if params[:language].present? && !PUBLISHED_LOCALES.map(&:to_s).include?(params[:language])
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
    Date.parse(value.to_s)
  rescue Date::Error
    nil
  end

  def filter_options
    {
      companies: AiChatConversation.joins(:company).distinct.order("companies.name")
        .pluck("companies.id", "companies.name")
        .map { |id, name| { value: id, name: name } },
      statuses: AiChatConversation.triage_statuses.keys.map do |status|
        { value: status, name: status.humanize }
      end,
      labels: AiChatConversation.label_counts(limit: LABEL_FILTER_LIMIT).map { |entry| entry[:label] },
      languages: PUBLISHED_LOCALES.map do |locale|
        { value: locale.to_s, name: locale.to_s == "vi" ? "Vietnamese" : "English" }
      end
    }
  end

  def stats
    scoped = AiChatConversation.with_ai_chat_messages
    {
      total: scoped.count,
      unreviewed: scoped.triage_status_unreviewed.count,
      last_7_days: scoped.where(created_at: 7.days.ago..).count,
      top_labels: AiChatConversation.label_counts(limit: 8)
    }
  end

  # One query for every row's first question (no N+1, no text search).
  def serialize_rows(rows)
    ids = rows.map(&:id)
    first_questions = AiChatMessage
      .select("DISTINCT ON (ai_chat_conversation_id) ai_chat_conversation_id, content, created_at")
      .where(ai_chat_conversation_id: ids)
      .order(:ai_chat_conversation_id, :created_at)
      .to_h { |message| [ message.ai_chat_conversation_id, message.content ] }
    counts = AiChatMessage.where(ai_chat_conversation_id: ids).group(:ai_chat_conversation_id).count

    rows.map { |row| serialize(row, first_question: first_questions[row.id], message_count: counts[row.id] || 0) }
  end

  def serialize(conversation, first_question:, message_count: nil)
    {
      id: conversation.id,
      company_name: conversation.company_name.presence || conversation.company&.name,
      employee_name: conversation.employee_name.presence || conversation.employee&.name,
      language: conversation.language,
      triage_status: conversation.triage_status,
      labels: conversation.labels,
      notes: conversation.notes,
      message_count: message_count.nil? ? conversation.ai_chat_messages.size : message_count,
      first_question: first_question,
      model: conversation.metadata["model"],
      company: conversation.company && { id: conversation.company.id, name: conversation.company.name },
      employee: conversation.employee && { id: conversation.employee.id, name: conversation.employee.name },
      reviewed_by: conversation.reviewed_by && {
        id: conversation.reviewed_by.id,
        name: conversation.reviewed_by.name.presence || conversation.reviewed_by.email.presence
      },
      reviewed_at: conversation.reviewed_at,
      last_message_at: conversation.last_message_at,
      created_at: conversation.created_at
    }
  end

  def serialize_message(message)
    {
      id: message.id,
      content: message.content,
      language: message.language,
      role: message.role,
      created_at: message.created_at
    }
  end
end
