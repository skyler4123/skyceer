# frozen_string_literal: true

# Demo AI conversation rows for the admin AI Conversations page.
#
# Called by Seed::DemoService after companies are enriched, so employees exist.
# Creates five conversations per company holding user questions in the live
# shape: one role: :user message per question under an AiChatConversation,
# with triage (status/labels/notes/reviewer) on the conversation taken from
# the group's last row — the same rule the backfill migration used. Model
# callbacks fill name snapshots and compute content_fingerprint.
#
# Rotation is deterministic by row index (docs/INIT_AND_ENRICH.md): statuses,
# labels, dates, reviewers, conversations, and question text never use sample/rand.
class Seed::AiChatMessageService
  ROWS_PER_COMPANY = 10
  CONVERSATION_SIZE = 2

  QUESTIONS = {
    "en" => [
      "How do I add a branch?",
      "Where do I see my payroll?",
      "How do I create an order?",
      "Why is my stock negative?",
      "How do I invite an employee?",
      "Where do I change permissions?"
    ],
    "vi" => [
      "Làm sao để thêm chi nhánh?",
      "Tôi xem bảng lương ở đâu?",
      "Làm sao để tạo đơn hàng?",
      "Vì sao tồn kho bị âm?",
      "Làm sao để mời nhân viên?",
      "Tôi đổi quyền ở đâu?"
    ]
  }.freeze

  TRIAGE_STATUSES = %i[unreviewed reviewing planned resolved dismissed].freeze

  LABEL_SETS = [
    [ "docs-gap" ],
    [ "faq-candidate" ],
    [ "onboarding", "docs-gap" ],
    [],
    [ "bug" ]
  ].freeze

  NOTES = {
    planned: "Add to FAQ.",
    resolved: "Docs updated.",
    dismissed: "Working as designed."
  }.freeze

  def self.create_samples!(companies:, reviewers:)
    raise ArgumentError, "reviewers must not be empty" if reviewers.empty?

    companies.each_with_index.flat_map do |company, company_index|
      seed_company(company, company_index, reviewers)
    end
  end

  def self.seed_company(company, company_index, reviewers)
    language = company.country_vn? ? "vi" : "en"
    questions = QUESTIONS.fetch(language)
    employees = company.employees.where.not(business_type: :owner).to_a
    employees = company.employees.to_a if employees.empty?
    row_employee = ->(i) { employees.any? ? employees[i % employees.length] : nil }
    row_created_at = ->(i) { (i * 5 + 1).days.ago }

    groups = (0...ROWS_PER_COMPANY).group_by { |i| i / CONVERSATION_SIZE }.values

    groups.flat_map do |indices|
      first_i = indices.first
      last_i = indices.last
      last_status = TRIAGE_STATUSES[last_i % TRIAGE_STATUSES.length]
      reviewed = last_status != :unreviewed

      conversation = AiChatConversation.create!(
        company: company,
        employee: row_employee.call(first_i),
        language: language,
        metadata: { "model" => ::Ai::Chat::Config::MODEL },
        triage_status: last_status,
        labels: indices.flat_map { |i| LABEL_SETS[i % LABEL_SETS.length] },
        notes: NOTES[last_status],
        reviewed_by: reviewed ? reviewer_employee(reviewers[(company_index + last_i) % reviewers.length]) : nil,
        reviewed_at: reviewed ? row_created_at.call(last_i) + 1.hour : nil,
        message_count: indices.size,
        last_message_at: row_created_at.call(last_i),
        created_at: row_created_at.call(first_i) - 2.days,
        updated_at: row_created_at.call(last_i)
      )

      indices.map do |i|
        AiChatMessage.create!(
          company: company,
          employee: row_employee.call(i),
          content: questions[i % questions.length],
          conversation: conversation,
          language: language,
          role: :user,
          metadata: { "model" => ::Ai::Chat::Config::MODEL },
          created_at: row_created_at.call(i),
          updated_at: row_created_at.call(i)
        )
      end
    end
  end
  # Reviewers arrive as staff Users (demo service); rows store their
  # system_employee identity like the live admin triage action.
  def self.reviewer_employee(reviewer)
    return reviewer if reviewer.is_a?(Employee)

    Employees::CreateSystemEmployeeService.call(user: reviewer)
  end

  private_class_method :seed_company, :reviewer_employee
end
