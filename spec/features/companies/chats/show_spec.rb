# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Companies::Chats Show", type: :feature, js: true do
  let(:company) { create(:company) }
  let(:owner) { company.user }

  before do
    stub_const("AI_STREAM_URL", "/test/ai_stream")
    sign_in(owner)
    page.execute_script("localStorage.clear()")

    company_data = JSON.parse(company.to_json).merge(
      "property_mappings" => [], "table_configs" => [], "categories" => [],
      "branches" => [], "departments" => [], "roles" => []
    )
    payload = {
      user: JSON.parse(owner.to_json),
      companies: [ company_data ],
      enums: {}, employees: []
    }

    page.execute_script("localStorage.setItem('client_cache_data', arguments[0])", payload.to_json)
    page.execute_script("localStorage.setItem('client_cache_version', 'forced')")
    page.execute_script("document.cookie = 'client_cache_version=forced; path=/'")
  end

  def open_chat
    visit company_chat_path(company)
    expect(page).to have_selector("deep-chat", wait: 15)

    page.document.synchronize(Capybara.default_max_wait_time) do
      ready = page.evaluate_script(
        "typeof document.querySelector('deep-chat')?.submitUserMessage === 'function'"
      )
      raise Capybara::ExpectationNotMet, "deep-chat is not ready" unless ready
    end
  end

  def submit_message(text)
    page.execute_script(
      "document.querySelector('deep-chat').submitUserMessage({text: arguments[0]})",
      text
    )
  end

  scenario "opens from the AI Assistant group and mounts the chat" do
    visit company_dashboards_path(company)

    expect(page).to have_link("Chat", href: company_chat_path(company), visible: :all, wait: 10)

    visit company_chat_path(company)

    expect(page).to have_current_path(company_chat_path(company))
    expect(page).to have_content("Chat", wait: 10)
    expect(page).to have_selector("deep-chat", wait: 15)
  end

  scenario "stretches the message box across the card with a bounded, bottom-anchored composer" do
    open_chat

    page.document.synchronize(Capybara.default_max_wait_time) do
      metrics = page.evaluate_script(<<~JS)
        (() => {
          const chat = document.querySelector('deep-chat');
          const root = chat.shadowRoot;
          const area = root.querySelector('#input');
          const box = root.querySelector('#text-input-container');
          const chatRect = chat.getBoundingClientRect();
          const areaRect = area.getBoundingClientRect();
          const boxRect = box.getBoundingClientRect();
          const areaStyle = getComputedStyle(area);
          const icon = root.querySelector('#submit-icon') || root.querySelector('.input-button svg') || root.querySelector('.input-button');
          const iconRect = icon?.getBoundingClientRect();
          return {
            ratio: boxRect.width / chatRect.width,
            bottomGap: chatRect.bottom - areaRect.bottom,
            leftGutter: boxRect.left - chatRect.left,
            rightGutter: chatRect.right - boxRect.right,
            iconRightGap: iconRect ? boxRect.right - iconRect.right : null,
            iconTopGap: iconRect ? iconRect.top - boxRect.top : null,
            iconBottomGap: iconRect ? boxRect.bottom - iconRect.bottom : null,
            borderTopWidth: areaStyle.borderTopWidth,
            paddingLeft: areaStyle.paddingLeft,
            boxHeight: boxRect.height,
            focusBorder: chat.textInput?.styles?.focus?.border
          };
        })()
      JS
      raise Capybara::ExpectationNotMet, "composer not full-bleed/bounded: #{metrics.inspect}" unless
        metrics["ratio"] > 0.9 && metrics["bottomGap"].abs <= 2 &&
        metrics["leftGutter"] >= 14 && metrics["rightGutter"] >= 14 &&
        !metrics["iconRightGap"].nil? && metrics["iconRightGap"] >= 2 &&
        !metrics["iconTopGap"].nil? && metrics["iconTopGap"] >= 0 &&
        !metrics["iconBottomGap"].nil? && metrics["iconBottomGap"] >= 0 &&
        metrics["borderTopWidth"] == "1px" && metrics["paddingLeft"] == "16px" &&
        metrics["boxHeight"] >= 44 && metrics["focusBorder"] == "1px solid var(--color-primary)"
    end
  end

  scenario "streams an assistant answer into the chat" do
    open_chat
    submit_message("Hello")

    page.document.synchronize(Capybara.default_max_wait_time) do
      messages = page.evaluate_script("document.querySelector('deep-chat').getMessages()")
      found = messages.any? { |message| message["text"].to_s.include?("Hello from the test stream.") }
      raise Capybara::ExpectationNotMet, "streamed answer not rendered" unless found
    end
  end

  scenario "shows the question-recording notice" do
    open_chat

    expect(page).to have_content(
      "Questions you send here are recorded and may be reviewed by platform staff to improve the product. Your company cannot see them."
    )
  end

  scenario "mints one conversation and stores the user question reported by the streamer" do
    open_chat

    submit_message("How do I create a branch?")

    page.document.synchronize(Capybara.default_max_wait_time) do
      messages = page.evaluate_script("document.querySelector('deep-chat').getMessages()")
      found = messages.any? { |message| message["text"].to_s.include?("Hello from the test stream.") }
      raise Capybara::ExpectationNotMet, "streamed answer not rendered" unless found
    end

    # The seam enqueues on the real Solid Queue adapter from the Puma
    # thread; perform_enqueued_jobs cannot flush that across threads, so
    # execute the enqueued job payload here (solid_queue_spec precedent).
    SolidQueue::Job.where(queue_name: "ai_chat_messages").find_each do |job|
      ActiveJob::Base.execute(job.arguments)
    end

    expect(AiChatConversation.count).to eq(1)
    conversation = AiChatConversation.last
    expect(conversation.company).to eq(company)
    expect(conversation.employee).to eq(company.employees.find_by(user: owner))
    expect(conversation.language).to eq("en")

    expect(conversation.ai_chat_messages.count).to eq(1)
    message = conversation.ai_chat_messages.first
    expect(message.company).to eq(company)
    expect(message.employee).to eq(company.employees.find_by(user: owner))
    expect(message.language).to eq("en")
    expect(message.content).to eq("How do I create a branch?")
    expect(message.role).to eq("user")
  end

  scenario "still streams the answer when reporting the question fails" do
    allow(Ai::Chat::RecordUserMessage).to receive(:call).and_raise(StandardError, "ingest down")
    open_chat
    submit_message("Hello")

    page.document.synchronize(Capybara.default_max_wait_time) do
      messages = page.evaluate_script("document.querySelector('deep-chat').getMessages()")
      found = messages.any? { |message| message["text"].to_s.include?("Hello from the test stream.") }
      raise Capybara::ExpectationNotMet, "streamed answer not rendered" unless found
    end
  end

  scenario "reuses the same conversation for a second message in the same sitting" do
    open_chat
    submit_message("First question")
    page.document.synchronize(Capybara.default_max_wait_time) do
      messages = page.evaluate_script("document.querySelector('deep-chat').getMessages()")
      found = messages.any? { |message| message["text"].to_s.include?("Hello from the test stream.") }
      raise Capybara::ExpectationNotMet, "first answer not rendered" unless found
    end

    submit_message("Second question")
    page.document.synchronize(Capybara.default_max_wait_time) do
      raise Capybara::ExpectationNotMet, "second conversation created" unless AiChatConversation.count == 1
    end

    expect(AiChatConversation.count).to eq(1)
  end

  scenario "records both questions of a follow-up exchange in the same conversation" do
    open_chat
    submit_message("How do permissions work?")
    page.document.synchronize(Capybara.default_max_wait_time) do
      messages = page.evaluate_script("document.querySelector('deep-chat').getMessages()")
      found = messages.any? { |message| message["text"].to_s.include?("Hello from the test stream.") }
      raise Capybara::ExpectationNotMet, "first answer not rendered" unless found
    end

    submit_message("can you tell me more about it")
    page.document.synchronize(Capybara.default_max_wait_time) do
      messages = page.evaluate_script("document.querySelector('deep-chat').getMessages()")
      answers = messages.count { |message| message["text"].to_s.include?("Hello from the test stream.") }
      raise Capybara::ExpectationNotMet, "follow-up answer not rendered" unless answers == 2
    end

    SolidQueue::Job.where(queue_name: "ai_chat_messages").find_each do |job|
      ActiveJob::Base.execute(job.arguments)
    end

    expect(AiChatConversation.count).to eq(1)
    conversation = AiChatConversation.last
    expect(conversation.ai_chat_messages.order(:id).pluck(:content)).to eq(
      [ "How do permissions work?", "can you tell me more about it" ]
    )
  end

  scenario "surfaces a stream error without leaving the page" do
    stub_const("AI_STREAM_URL", "/test/ai_stream_error")
    open_chat
    submit_message("Hello")

    expect(page).to have_content("The AI assistant is unavailable.", wait: 10)
    expect(page).to have_current_path(company_chat_path(company))
  end

  scenario "blocks a question over the per-minute limit and explains why" do
    Rails.global_cache.delete_matched("rate-limit:companies/chats:questions_*")
    Rails.global_cache.increment(
      "rate-limit:companies/chats:questions_minute:#{company.employees.find_by!(user: owner).id}",
      Ai::Chat::Config::REQUESTS_PER_MINUTE,
      expires_in: 1.minute
    )

    open_chat
    submit_message("Hello")

    expect(page).to have_content(Ai::Chat::Config.minute_limit_message, wait: 10)
    expect(page).to have_current_path(company_chat_path(company))

    messages = page.evaluate_script("document.querySelector('deep-chat').getMessages()")
    streamed = messages.any? { |message| message["text"].to_s.include?("Hello from the test stream.") }
    expect(streamed).to be(false)
  end
end
