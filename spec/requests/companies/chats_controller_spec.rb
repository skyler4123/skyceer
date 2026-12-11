# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Companies::Chats", type: :request do
  let(:company) { create(:company) }
  let(:owner_user) { company.user }

  around do |example|
    original = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = false
    example.run
    ActionController::Base.allow_forgery_protection = original
  end

  describe "GET /companies/:id/chat" do
    context "when authenticated as an employee" do
      before { get sign_in_for_test_path(email: owner_user.email) }

      it "returns the HTML shell" do
        get company_chat_path(company)

        expect(response).to have_http_status(:ok)
      end
    end

    context "when not signed in" do
      it "redirects away" do
        get company_chat_path(company)

        expect(response).to have_http_status(:redirect)
      end
    end

    context "when signed in without an employee record in the company" do
      let(:outsider) { create(:user) }

      before { get sign_in_for_test_path(email: outsider.email) }

      it "does not open the page" do
        get company_chat_path(company)

        expect(response).to have_http_status(:redirect)
      end
    end
  end

  describe "POST /companies/:id/chat/messages" do
    let(:conversation_id) { SecureRandom.uuid }
    let(:json_headers) { { "Accept" => "application/json" } }
    let(:params) do
      { message: { content: "How do I add a branch?", conversation_id: conversation_id } }
    end

    context "when authenticated as an employee" do
      before { get sign_in_for_test_path(email: owner_user.email) }

      it "stores the question for the current company and employee" do
        expect { post company_chat_message_path(company), params: params, headers: json_headers }
          .to change(AiChatMessage, :count).by(1)

        expect(response).to have_http_status(:created)
        expect(response.parsed_body["message"]).to eq("Question saved.")

        message = AiChatMessage.last
        expect(message.company).to eq(company)
        expect(message.employee).to eq(company.employees.find_by(user: owner_user))
        expect(message.content).to eq("How do I add a branch?")
        expect(message.role).to eq("user")
        expect(message.conversation_id).to eq(conversation_id)
        expect(message.metadata["model"]).to eq(Ai::Chat::Config::MODEL)
        expect(message.content_fingerprint).to be_present
      end

      it "stores the cookie language and falls back to the default" do
        cookies[:language_code] = "vi"
        post company_chat_message_path(company), params: params, headers: json_headers
        expect(AiChatMessage.last.language).to eq("vi")

        cookies[:language_code] = "fr"
        post company_chat_message_path(company), params: params, headers: json_headers
        expect(AiChatMessage.last.language).to eq("en")
      end

      it "replaces a missing or malformed conversation id with a UUID" do
        post company_chat_message_path(company),
          params: { message: { content: "Where is the invoice page?", conversation_id: "not-a-uuid" } },
          headers: json_headers

        message = AiChatMessage.last
        expect(message.conversation_id).to be_present
        expect(message.conversation_id).to match(/\A[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\z/i)
      end

      it "returns 422 with errors and stores nothing for blank content" do
        expect do
          post company_chat_message_path(company),
            params: { message: { content: "   ", conversation_id: conversation_id } },
            headers: json_headers
        end.not_to change(AiChatMessage, :count)

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.parsed_body["errors"]).to include("Content can't be blank")
      end

      it "returns 422 for a malformed message payload" do
        expect do
          post company_chat_message_path(company), params: { message: "not-a-hash" }, headers: json_headers
        end.not_to change(AiChatMessage, :count)

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.parsed_body["errors"]).to be_present
      end
    end

    context "when signed in as platform staff with an employee record" do
      let(:staff) { create(:user, :admin) }
      let!(:staff_employee) { create(:employee, company: company, user: staff) }

      before { get sign_in_for_test_path(email: staff.email) }

      it "stores nothing and returns 204" do
        expect { post company_chat_message_path(company), params: params, headers: json_headers }
          .not_to change(AiChatMessage, :count)

        expect(response).to have_http_status(:no_content)
      end
    end

    context "when not signed in" do
      it "redirects away and stores nothing" do
        expect { post company_chat_message_path(company), params: params, headers: json_headers }
          .not_to change(AiChatMessage, :count)

        expect(response).to have_http_status(:redirect)
      end
    end
  end

  describe "POST /companies/:id/chat/token" do
    context "when authenticated as an employee" do
      before { get sign_in_for_test_path(email: owner_user.email) }

      it "returns only the stream URL, token, and expiry" do
        post company_chat_token_path(company), headers: { "Accept" => "application/json" }

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body.keys).to contain_exactly("stream_url", "token", "expires_at")
        expect(response.headers["Cache-Control"]).to include("no-store")
      end

      it "issues a token that verifies for this employee and company" do
        post company_chat_token_path(company), headers: { "Accept" => "application/json" }

        claims = Ai::Chat::Token.verify(response.parsed_body["token"])
        employee = company.employees.find_by(user: owner_user)

        expect(claims).to include(
          "emp" => employee.id,
          "cid" => company.id
        )
        expect(claims).not_to have_key("sub")
      end
    end

    context "when the company is suspended" do
      let(:company) { create(:company) }

      before do
        company.update!(workflow_status: :suspend)
        get sign_in_for_test_path(email: owner_user.email)
      end

      it "blocks the token" do
        post company_chat_token_path(company), headers: { "Accept" => "application/json" }

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when the per-employee limits are reached" do
      let(:json_headers) { { "Accept" => "application/json" } }
      let(:owner_employee) { company.employees.find_by!(user: owner_user) }
      let(:minute_key) { "rate-limit:companies/chats:questions_minute:#{owner_employee.id}" }
      let(:day_key) do
        "rate-limit:companies/chats:questions_day:employee:#{owner_employee.id}:#{LocalTime.today(company)}"
      end

      before do
        get sign_in_for_test_path(email: owner_user.email)
        # Redis counters outlive a test run; clear the chat namespace so a rerun
        # on the same local day starts from zero.
        Rails.global_cache.delete_matched("rate-limit:companies/chats:questions_*")
      end

      def post_token
        post company_chat_token_path(company), headers: { "Accept" => "application/json" }
      end

      it "allows five questions in a minute and blocks the sixth" do
        5.times do
          post_token
          expect(response).to have_http_status(:ok)
        end

        post_token

        expect(response).to have_http_status(:too_many_requests)
        expect(response.parsed_body["errors"]).to eq([ Ai::Chat::Config.minute_limit_message ])
        expect(response.headers["Cache-Control"]).to include("no-store")
      end

      it "blocks the question after the daily limit" do
        Rails.global_cache.increment(day_key, Ai::Chat::Config::QUESTIONS_PER_DAY, expires_in: 1.day)

        post_token

        expect(response).to have_http_status(:too_many_requests)
        expect(response.parsed_body["errors"]).to eq([ Ai::Chat::Config.daily_limit_message ])
      end

      it "does not spend daily quota when the per-minute limit blocks the request" do
        Rails.global_cache.increment(
          minute_key, Ai::Chat::Config::REQUESTS_PER_MINUTE, expires_in: 1.minute
        )

        post_token

        expect(response).to have_http_status(:too_many_requests)
        expect(Rails.global_cache.read(day_key, raw: true)).to be_nil
      end

      it "resets the daily limit at the company's local midnight, not UTC" do
        company.update!(timezone: :plus_7)
        Rails.global_cache.increment(day_key, Ai::Chat::Config::QUESTIONS_PER_DAY, expires_in: 1.day)
        post_token
        expect(response).to have_http_status(:too_many_requests)

        local_midnight = LocalTime.day_range(LocalTime.today(company) + 1, company).first

        travel_to(local_midnight - 1.minute) do
          post_token
          expect(response).to have_http_status(:too_many_requests)
        end

        travel_to(local_midnight + 1.minute) do
          post_token
          expect(response).to have_http_status(:ok)
        end
      end

      it "does not block another employee in the same company" do
        Rails.global_cache.increment(
          minute_key, Ai::Chat::Config::REQUESTS_PER_MINUTE, expires_in: 1.minute
        )
        post_token
        expect(response).to have_http_status(:too_many_requests)

        other_user = create(:user)
        create(:employee, company: company, user: other_user)
        get sign_in_for_test_path(email: other_user.email)

        post_token
        expect(response).to have_http_status(:ok)
      end

      it "gives the same login a separate quota per employee record across companies" do
        other_company = create(:company)
        create(:employee, company: other_company, user: owner_user)
        Rails.global_cache.increment(
          minute_key, Ai::Chat::Config::REQUESTS_PER_MINUTE, expires_in: 1.minute
        )

        post_token
        expect(response).to have_http_status(:too_many_requests)

        post company_chat_token_path(other_company), headers: { "Accept" => "application/json" }
        expect(response).to have_http_status(:ok)
      end

      it "exempts platform staff from both limits" do
        staff = create(:user, :admin)
        staff_employee = create(:employee, company: company, user: staff)
        get sign_in_for_test_path(email: staff.email)

        Rails.global_cache.increment(
          "rate-limit:companies/chats:questions_minute:#{staff_employee.id}",
          Ai::Chat::Config::REQUESTS_PER_MINUTE, expires_in: 1.minute
        )
        Rails.global_cache.increment(
          "rate-limit:companies/chats:questions_day:employee:#{staff_employee.id}:#{LocalTime.today(company)}",
          Ai::Chat::Config::QUESTIONS_PER_DAY, expires_in: 1.day
        )

        post_token

        expect(response).to have_http_status(:ok)
      end
    end
  end
end
