# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin::AiChatMessages", type: :request do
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

  def create_question(company:, content:, **attrs)
    AiChatMessage.create!(
      company: company,
      employee: company.employees.first,
      content: content,
      conversation: AiChatConversation.create!(company: company, employee: company.employees.first),
      **attrs
    )
  end

  let!(:question) do
    create_question(company: company, content: "How do I add a branch?", labels: [ "docs-gap" ])
  end
  let!(:other_question) do
    create_question(
      company: other_company,
      content: "Where is the invoice page?",
      labels: [ "bug" ],
      language: "vi",
      triage_status: :reviewing
    )
  end

  describe "GET /admin/ai_chat_messages" do
    context "when signed in as an admin" do
      before { get sign_in_for_test_path(email: admin.email) }

      it "renders the HTML shell" do
        get admin_ai_chat_messages_path

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("admin--ai-chat-messages--index")
      end

      it "lists questions with snapshots, stats, and filter options" do
        get admin_ai_chat_messages_path, headers: json_headers

        expect(response).to have_http_status(:ok)
        body = response.parsed_body

        expect(body["ai_chat_messages"].map { |message| message["content"] })
          .to contain_exactly("How do I add a branch?", "Where is the invoice page?")

        serialized = body["ai_chat_messages"].find { |message| message["id"] == question.id }
        expect(serialized).to include(
          "company_name" => company.name,
          "employee_name" => company.employees.first.name,
          "triage_status" => "unreviewed",
          "labels" => [ "docs-gap" ]
        )
        expect(serialized["company"]).to include("id" => company.id, "name" => company.name)

        expect(body["stats"]).to include("total" => 2, "unreviewed" => 1, "last_7_days" => 2)
        expect(body["stats"]["top_labels"]).to contain_exactly(
          { "label" => "bug", "count" => 1 },
          { "label" => "docs-gap", "count" => 1 }
        )

        expect(body["filters"]["companies"].map { |option| option["name"] })
          .to contain_exactly(company.name, other_company.name)
        expect(body["filters"]["statuses"].map { |option| option["value"] })
          .to match_array(%w[unreviewed reviewing planned resolved dismissed])
        expect(body["filters"]["labels"]).to contain_exactly("bug", "docs-gap")
        expect(body["filters"]["languages"].map { |option| option["value"] }).to match_array(%w[en vi])
      end

      it "filters by company, status, label, and language" do
        get admin_ai_chat_messages_path, params: { company_id: company.id }, headers: json_headers
        expect(contents(response)).to contain_exactly("How do I add a branch?")

        get admin_ai_chat_messages_path, params: { triage_status: "reviewing" }, headers: json_headers
        expect(contents(response)).to contain_exactly("Where is the invoice page?")

        get admin_ai_chat_messages_path, params: { label: "docs-gap" }, headers: json_headers
        expect(contents(response)).to contain_exactly("How do I add a branch?")

        get admin_ai_chat_messages_path, params: { language: "vi" }, headers: json_headers
        expect(contents(response)).to contain_exactly("Where is the invoice page?")
      end

      it "filters by created_at date range" do
        old = create_question(company: company, content: "Old question", created_at: 10.days.ago)

        get admin_ai_chat_messages_path, params: { from: 7.days.ago.to_date.to_s }, headers: json_headers
        expect(contents(response)).not_to include("Old question")

        get admin_ai_chat_messages_path, params: { to: 7.days.ago.to_date.to_s }, headers: json_headers
        expect(contents(response)).to contain_exactly("Old question")
      end

      it "uses Meilisearch for q and intersects the ids with the SQL scope" do
        allow(AiChatMessage).to receive(:ms_raw_search).and_return({ "hits" => [ { "id" => question.id } ] })

        get admin_ai_chat_messages_path, params: { q: "branch" }, headers: json_headers

        expect(AiChatMessage).to have_received(:ms_raw_search).with("branch", hits_per_page: 1_000)
        expect(contents(response)).to contain_exactly("How do I add a branch?")
      end

      it "returns 422 errors for invalid filters" do
        [
          [ { triage_status: "nope" }, "unknown status filter" ],
          [ { language: "fr" }, "unknown language filter" ],
          [ { company_id: SecureRandom.uuid }, "unknown company filter" ],
          [ { from: "not-a-date" }, "invalid from date" ],
          [ { to: "not-a-date" }, "invalid to date" ]
        ].each do |params, error|
          get admin_ai_chat_messages_path, params: params, headers: json_headers

          expect(response).to have_http_status(:unprocessable_content)
          expect(response.parsed_body["errors"]).to include(error)
        end
      end

      it "returns 503 when Meilisearch fails" do
        allow(AiChatMessage).to receive(:ms_raw_search).and_raise(Meilisearch::Error.new("down"))

        get admin_ai_chat_messages_path, params: { q: "branch" }, headers: json_headers

        expect(response).to have_http_status(:service_unavailable)
        expect(response.parsed_body["errors"]).to include("Search is temporarily unavailable. Please try again.")
      end
    end

    context "when signed in as a non-admin" do
      before { get sign_in_for_test_path(email: owner.email) }

      it "redirects to root" do
        get admin_ai_chat_messages_path

        expect(response).to have_http_status(:redirect)
        expect(response).to redirect_to(root_path)
      end
    end
  end

  describe "PATCH /admin/ai_chat_messages/:id" do
    before { get sign_in_for_test_path(email: admin.email) }

    it "updates status, labels, and notes and stamps the reviewer" do
      patch admin_ai_chat_message_path(question), params: {
        ai_chat_message: {
          triage_status: "planned",
          labels: [ " Docs-Gap ", "docs-gap", "FAQ" ],
          notes: "Add to FAQ"
        }
      }, headers: json_headers

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["message"]).to eq("Question updated.")

      question.reload
      expect(question.triage_status).to eq("planned")
      expect(question.labels).to eq(%w[docs-gap faq])
      expect(question.notes).to eq("Add to FAQ")
      expect(question.reviewed_by).to eq(Employees::CreateSystemEmployeeService.call(user: admin))
      expect(question.reviewed_at).to be_present
    end

    it "returns 422 errors for an unknown triage status" do
      patch admin_ai_chat_message_path(question), params: {
        ai_chat_message: { triage_status: "nope" }
      }, headers: json_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to be_present
      expect(question.reload.triage_status).to eq("unreviewed")
    end

    it "keeps existing labels when the labels key is omitted" do
      patch admin_ai_chat_message_path(question), params: {
        ai_chat_message: { notes: "Keep the labels" }
      }, headers: json_headers

      expect(response).to have_http_status(:ok)
      expect(question.reload.labels).to eq([ "docs-gap" ])
    end

    it "returns 422 for a malformed update payload" do
      patch admin_ai_chat_message_path(question), params: { ai_chat_message: "nope" }, headers: json_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to be_present
      expect(question.reload.triage_status).to eq("unreviewed")
    end
  end

  def contents(response)
    response.parsed_body["ai_chat_messages"].map { |message| message["content"] }
  end
end
