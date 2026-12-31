# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Admin::AiChatConversations Show", type: :feature, js: true do
  let(:admin) { create(:user, :admin) }
  let!(:system_record) { System.find_or_create_by!(code: "system_global") { |s| s.name = "Spec System" } }
  let(:company) { create(:company) }

  def build_conversation(contents, **attrs)
    conversation = AiChatConversation.create!(
      company: company, employee: company.employees.first, message_count: contents.size, **attrs
    )
    contents.each do |content|
      AiChatMessage.create!(company: company, employee: company.employees.first, content: content, conversation: conversation)
    end
    conversation
  end

  before { sign_in(admin) }

  scenario "opens from the index and lists the user messages in order" do
    conversation = build_conversation([ "How do I add an employee?", "And how do I invite staff?" ])

    visit admin_ai_chat_conversations_path
    expect(page).to have_content("How do I add an employee?", wait: 10)
    click_link "How do I add an employee?"

    expect(page).to have_current_path(admin_ai_chat_conversation_path(conversation), wait: 10)
    expect(page).to have_content(company.name, wait: 10)
    expect(page).to have_content("How do I add an employee?")
    expect(page).to have_content("And how do I invite staff?")

    first_index = page.text.index("How do I add an employee?")
    second_index = page.text.index("And how do I invite staff?")
    expect(first_index).to be < second_index
  end

  scenario "renders a script-like question as text, not markup" do
    build_conversation([ "<script>alert('xss')</script>" ])

    visit admin_ai_chat_conversations_path
    expect(page).to have_content("<script>alert('xss')</script>", wait: 10)
    click_link "<script>alert('xss')</script>"

    expect(page).to have_content("<script>alert('xss')</script>", wait: 10)
    expect(page).not_to have_selector("script", text: "alert('xss')")
  end

  scenario "shows an empty state when nothing is stored yet" do
    conversation = AiChatConversation.create!(company: company, employee: company.employees.first)

    visit admin_ai_chat_conversation_path(conversation)

    expect(page).to have_content("No messages stored yet.", wait: 10)
  end

  scenario "links back to the conversations index" do
    conversation = build_conversation([ "How do I add an employee?" ])

    visit admin_ai_chat_conversation_path(conversation)
    expect(page).to have_content("How do I add an employee?", wait: 10)

    click_link "Back to AI Conversations"

    expect(page).to have_current_path(admin_ai_chat_conversations_path, wait: 10)
  end
end
