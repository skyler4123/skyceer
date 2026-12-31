# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Admin::AiChatConversations", type: :feature, js: true do
  let(:admin) { create(:user, :admin) }
  let!(:system_record) { System.find_or_create_by!(code: "system_global") { |s| s.name = "Spec System" } }
  let(:company_a) { create(:company) }
  let(:company_b) { create(:company) }

  def build_conversation(company, contents, **attrs)
    conversation = AiChatConversation.create!(
      company: company, employee: company.employees.first, message_count: contents.size, **attrs
    )
    contents.each do |content|
      AiChatMessage.create!(company: company, employee: company.employees.first, content: content, ai_chat_conversation: conversation)
    end
    conversation
  end

  let!(:conversation_a) do
    build_conversation(company_a, [ "How do I add an employee?", "And how do I invite staff?" ])
  end
  let!(:conversation_b) do
    build_conversation(
      company_b, [ "Where is the invoice page?" ],
      triage_status: :reviewing, labels: [ "docs-gap" ]
    )
  end

  before { sign_in(admin) }

  scenario "shows the sidebar link, page title, and both companies' conversations" do
    visit admin_ai_chat_conversations_path

    expect(page).to have_link("AI Conversations", href: admin_ai_chat_conversations_path)
    expect(page).to have_content("AI Conversations", wait: 10)
    expect(page).to have_content("How do I add an employee?")
    expect(page).to have_content("Where is the invoice page?")
    expect(page).to have_content(company_a.name)
    expect(page).to have_content(company_b.name)
  end

  scenario "filters by company" do
    visit admin_ai_chat_conversations_path
    expect(page).to have_content("How do I add an employee?", wait: 10)

    select company_a.name, from: "Filter by company"
    click_button "Filter"

    expect(page).to have_content("How do I add an employee?", wait: 10)
    expect(page).not_to have_content("Where is the invoice page?")
  end

  scenario "triages a conversation and persists status, label, and notes" do
    visit admin_ai_chat_conversations_path
    expect(page).to have_content("How do I add an employee?", wait: 10)

    within("tr", text: "How do I add an employee?") { click_button "Review" }
    expect(page).to have_content("Review conversation", wait: 10)

    within(".swal2-popup") do
      select "Planned", from: "Status"
      fill_in "Add label", with: "docs-gap"
      click_button "Add"
      fill_in "Notes", with: "Add to FAQ"
      click_button "Save"
    end

    expect(page).to have_content("Conversation updated.", wait: 10)

    within("tr", text: "How do I add an employee?") do
      expect(page).to have_content("Planned")
      expect(page).to have_content("docs-gap")
    end

    within("tr", text: "How do I add an employee?") { click_button "Review" }
    within(".swal2-popup") do
      expect(page).to have_field("Notes", with: "Add to FAQ")
      expect(page).to have_select("Status", selected: "Planned")
      expect(page).to have_field("Add label")
    end
  end

  scenario "shows the empty state when there are no conversations with messages" do
    AiChatMessage.delete_all

    visit admin_ai_chat_conversations_path

    expect(page).to have_content("No AI conversations yet.", wait: 10)
    expect(page).to have_content("Questions asked in AI Assistant → Chat will appear here.")
  end

  scenario "redirects a company owner to root" do
    sign_in(company_a.user)

    visit admin_ai_chat_conversations_path

    expect(page).to have_current_path(root_path, wait: 10)
  end
end
