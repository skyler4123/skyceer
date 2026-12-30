# frozen_string_literal: true

require "rails_helper"

RSpec.feature "Admin::AiChatMessages", type: :feature, js: true do
  let(:admin) { create(:user, :admin) }
  let!(:system_record) { System.find_or_create_by!(code: "system_global") { |s| s.name = "Spec System" } }
  let(:company_a) { create(:company) }
  let(:company_b) { create(:company) }

  let!(:question_a) do
    AiChatMessage.create!(
      company: company_a,
      employee: company_a.employees.first,
      content: "How do I add an employee?",
      conversation: AiChatConversation.create!(company: company_a, employee: company_a.employees.first)
    )
  end
  let!(:question_b) do
    AiChatMessage.create!(
      company: company_b,
      content: "Where is the invoice page?",
      conversation: AiChatConversation.create!(company: company_b),
      triage_status: :reviewing,
      labels: [ "docs-gap" ]
    )
  end

  before { sign_in(admin) }

  scenario "shows the sidebar link, page title, and both companies' questions" do
    visit admin_ai_chat_messages_path

    expect(page).to have_link("AI Questions", href: admin_ai_chat_messages_path)
    expect(page).to have_content("AI Questions", wait: 10)
    expect(page).to have_content("How do I add an employee?")
    expect(page).to have_content("Where is the invoice page?")
    expect(page).to have_content(company_a.name)
    expect(page).to have_content(company_b.name)
  end

  scenario "filters by company" do
    visit admin_ai_chat_messages_path
    expect(page).to have_content("How do I add an employee?", wait: 10)

    select company_a.name, from: "Filter by company"
    click_button "Filter"

    expect(page).to have_content("How do I add an employee?", wait: 10)
    expect(page).not_to have_content("Where is the invoice page?")
  end

  scenario "triages a question and persists status, label, and notes" do
    visit admin_ai_chat_messages_path
    expect(page).to have_content("How do I add an employee?", wait: 10)

    within("tr", text: "How do I add an employee?") { click_button "Review" }
    expect(page).to have_content("Review question", wait: 10)

    within(".swal2-popup") do
      select "Planned", from: "Status"
      fill_in "Add label", with: "docs-gap"
      click_button "Add"
      fill_in "Notes", with: "Add to FAQ"
      click_button "Save"
    end

    expect(page).to have_content("Question updated.", wait: 10)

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

  scenario "removes the last label and persists the empty list" do
    visit admin_ai_chat_messages_path
    expect(page).to have_content("Where is the invoice page?", wait: 10)

    within("tr", text: "Where is the invoice page?") { click_button "Review" }
    within(".swal2-popup") do
      click_button "×"
      expect(page).to have_content("No labels yet.")
      click_button "Save"
    end

    expect(page).to have_content("Question updated.", wait: 10)
    expect(question_b.reload.labels).to eq([])
    within("tr", text: "Where is the invoice page?") do
      expect(page).not_to have_content("docs-gap")
    end
  end

  scenario "renders a script-like question as text, not markup" do
    AiChatMessage.create!(
      company: company_a,
      content: "<script>alert('xss')</script>",
      conversation: AiChatConversation.create!(company: company_a)
    )

    visit admin_ai_chat_messages_path

    expect(page).to have_content("<script>alert('xss')</script>", wait: 10)
    expect(page).not_to have_selector("script", text: "alert('xss')")
  end

  scenario "shows the empty state when there are no questions" do
    AiChatMessage.delete_all

    visit admin_ai_chat_messages_path

    expect(page).to have_content("No AI questions yet.", wait: 10)
    expect(page).to have_content("Questions asked in AI Assistant → Chat will appear here.")
  end

  scenario "redirects a company owner to root" do
    sign_in(company_a.user)

    visit admin_ai_chat_messages_path

    expect(page).to have_current_path(root_path, wait: 10)
  end
end
