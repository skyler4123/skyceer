# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin::AiChatConversations", type: :request do
  let(:admin) { create(:user, :admin) }
  let!(:system_record) { System.find_or_create_by!(code: "system_global") { |s| s.name = "Spec System" } }
  let(:company) { create(:company) }
  let(:other_company) { create(:company) }
  let(:owner) { company.user }
  let(:json_headers) { { "ACCEPT" => "application/json" } }

  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
    ActionController::Base.allow_forgery_protection = original
  end

  def create_conversation(company:, contents: [ "How do I add a branch?" ], **attrs)
    conversation = AiChatConversation.create!(company: company, employee: company.employees.first, **attrs)
    contents.each do |content|
      AiChatMessage.create!(company: company, employee: company.employees.first, content: content, ai_chat_conversation: conversation)
    end
    conversation
  end

  let!(:conversation) { create_conversation(company: company, labels: [ "docs-gap" ]) }
  let!(:other_conversation) do
    create_conversation(
      company: other_company, contents: [ "Where is the invoice page?" ],
      labels: [ "bug" ], language: "vi", triage_status: :reviewing
    )
  end
  let!(:empty_conversation) { AiChatConversation.create!(company: company, employee: company.employees.first) }

  describe "GET /admin/ai_chat_conversations" do
    context "when signed in as an admin" do
      before { get sign_in_for_test_path(email: admin.email) }

      it "renders the HTML shell" do
        get admin_ai_chat_conversations_path

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("admin--ai-chat-conversations--index")
      end

      it "lists conversations that have messages, with stats and filter options" do
        get admin_ai_chat_conversations_path, headers: json_headers

        expect(response).to have_http_status(:ok)
        body = response.parsed_body

        expect(body["ai_chat_conversations"].map { |row| row["id"] })
          .to contain_exactly(conversation.id, other_conversation.id)

        serialized = body["ai_chat_conversations"].find { |row| row["id"] == conversation.id }
        expect(serialized).to include(
          "company_name" => company.name,
          "employee_name" => company.employees.first.name,
          "triage_status" => "unreviewed",
          "labels" => [ "docs-gap" ],
          "message_count" => 1,
          "first_question" => "How do I add a branch?"
        )
        expect(serialized["company"]).to include("id" => company.id, "name" => company.name)

        expect(body["stats"]).to include("total" => 2, "unreviewed" => 1, "last_7_days" => 2)
        expect(body["stats"]["top_labels"]).to contain_exactly(
          { "label" => "bug", "count" => 1 },
          { "label" => "docs-gap", "count" => 1 }
        )
        expect(body["filters"]["statuses"].map { |option| option["value"] })
          .to match_array(%w[unreviewed reviewing planned resolved dismissed])
        expect(body["filters"]["labels"]).to contain_exactly("bug", "docs-gap")
        expect(body["filters"]["languages"].map { |option| option["value"] }).to match_array(%w[en vi es fr id])
        expect(body["filters"]["languages"].map { |option| option["name"] }).to match_array([ "English", "Tiếng Việt", "Español", "Français", "Bahasa Indonesia" ])
      end

      it "filters by company, status, label, and language" do
        get admin_ai_chat_conversations_path, params: { company_id: company.id }, headers: json_headers
        expect(conversation_ids(response)).to contain_exactly(conversation.id)

        get admin_ai_chat_conversations_path, params: { triage_status: "reviewing" }, headers: json_headers
        expect(conversation_ids(response)).to contain_exactly(other_conversation.id)

        get admin_ai_chat_conversations_path, params: { label: "docs-gap" }, headers: json_headers
        expect(conversation_ids(response)).to contain_exactly(conversation.id)

        get admin_ai_chat_conversations_path, params: { language: "vi" }, headers: json_headers
        expect(conversation_ids(response)).to contain_exactly(other_conversation.id)
      end

      it "filters by created_at date range" do
        old = create_conversation(company: company, contents: [ "Old question" ], created_at: 10.days.ago)

        get admin_ai_chat_conversations_path, params: { from: 7.days.ago.to_date.to_s }, headers: json_headers
        expect(conversation_ids(response)).not_to include(old.id)

        get admin_ai_chat_conversations_path, params: { to: 7.days.ago.to_date.to_s }, headers: json_headers
        expect(conversation_ids(response)).to contain_exactly(old.id)
      end

      it "returns 422 errors for invalid filters" do
        [
          [ { triage_status: "nope" }, "unknown status filter" ],
          [ { language: "xx" }, "unknown language filter" ],
          [ { company_id: SecureRandom.uuid }, "unknown company filter" ],
          [ { from: "not-a-date" }, "invalid from date" ],
          [ { to: "not-a-date" }, "invalid to date" ]
        ].each do |params, error|
          get admin_ai_chat_conversations_path, params: params, headers: json_headers

          expect(response).to have_http_status(:unprocessable_content)
          expect(response.parsed_body["errors"]).to include(error)
        end
      end
    end

    context "when signed in as a non-admin" do
      before { get sign_in_for_test_path(email: owner.email) }

      it "redirects to root" do
        get admin_ai_chat_conversations_path

        expect(response).to have_http_status(:redirect)
        expect(response).to redirect_to(root_path)
      end
    end
  end

  describe "GET /admin/ai_chat_conversations/:id" do
    before { get sign_in_for_test_path(email: admin.email) }

    it "renders the HTML shell" do
      get admin_ai_chat_conversation_path(conversation)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("admin--ai-chat-conversations--show")
    end

    it "returns the conversation with its user messages in order" do
      second = AiChatMessage.create!(
        company: company, employee: company.employees.first,
        content: "And how do I invite staff?", ai_chat_conversation: conversation
      )

      get admin_ai_chat_conversation_path(conversation), headers: json_headers

      expect(response).to have_http_status(:ok)
      body = response.parsed_body
      expect(body["ai_chat_conversation"]).to include(
        "id" => conversation.id,
        "company_name" => company.name,
        "message_count" => 2
      )
      expect(body["messages"].map { |message| message["id"] })
        .to eq(conversation.ai_chat_messages.order(:created_at).map(&:id))
      expect(body["messages"].map { |message| message["content"] })
        .to eq([ "How do I add a branch?", "And how do I invite staff?" ])
      expect(body["messages"].last["id"]).to eq(second.id)
    end

    it "returns an empty message list for a conversation with nothing stored yet" do
      get admin_ai_chat_conversation_path(empty_conversation), headers: json_headers

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["messages"]).to eq([])
    end
  end

  describe "PATCH /admin/ai_chat_conversations/:id" do
    before { get sign_in_for_test_path(email: admin.email) }

    it "updates status, labels, and notes and stamps the reviewer" do
      patch admin_ai_chat_conversation_path(conversation), params: {
        ai_chat_conversation: {
          triage_status: "planned",
          labels: [ " Docs-Gap ", "docs-gap", "FAQ" ],
          notes: "Add to FAQ"
        }
      }, headers: json_headers

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["message"]).to eq("Conversation updated.")

      conversation.reload
      expect(conversation.triage_status).to eq("planned")
      expect(conversation.labels).to eq(%w[docs-gap faq])
      expect(conversation.notes).to eq("Add to FAQ")
      expect(conversation.reviewed_by).to eq(Employees::CreateSystemEmployeeService.call(user: admin))
      expect(conversation.reviewed_at).to be_present
    end

    it "returns 422 errors for an unknown triage status" do
      patch admin_ai_chat_conversation_path(conversation), params: {
        ai_chat_conversation: { triage_status: "nope" }
      }, headers: json_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to be_present
      expect(conversation.reload.triage_status).to eq("unreviewed")
    end

    it "keeps existing labels when the labels key is omitted" do
      patch admin_ai_chat_conversation_path(conversation), params: {
        ai_chat_conversation: { notes: "Keep the labels" }
      }, headers: json_headers

      expect(response).to have_http_status(:ok)
      expect(conversation.reload.labels).to eq([ "docs-gap" ])
    end

    it "returns 422 for a malformed update payload" do
      patch admin_ai_chat_conversation_path(conversation), params: { ai_chat_conversation: "nope" }, headers: json_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to be_present
      expect(conversation.reload.triage_status).to eq("unreviewed")
    end
  end

  def conversation_ids(response)
    response.parsed_body["ai_chat_conversations"].map { |row| row["id"] }
  end
end
