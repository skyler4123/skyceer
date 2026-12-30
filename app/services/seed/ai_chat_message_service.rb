# Demo AI question log rows for the admin AI Questions page.
#
# Called by Seed::DemoService after companies are enriched, so employees exist.
# Rows match the capture endpoint's shape (Companies::ChatsController#record_message):
# one role: :user row per question, company/employee attribution, a UUID
# conversation id, and metadata.model. The model callbacks fill name snapshots,
# normalize labels, and compute content_fingerprint.
#
# Rotation is deterministic by row index (docs/INIT_AND_ENRICH.md): statuses,
# labels, dates, reviewers, conversations, and question text never use sample/rand.
class Seed::AiChatMessageService
  ROWS_PER_COMPANY = 10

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
    conversation_ids = 4.times.map { SecureRandom.uuid }
    conversations_by_uuid = {}

    ROWS_PER_COMPANY.times.map do |i|
      status = TRIAGE_STATUSES[i % TRIAGE_STATUSES.length]
      reviewed = status != :unreviewed
      created_at = (i * 5 + 1).days.ago
      row_employee = employees.any? ? employees[i % employees.length] : nil
      conversation = conversations_by_uuid[conversation_ids[i / 3]] ||= AiChatConversation.create!(
        company: company, employee: row_employee, language: language,
        metadata: { "model" => ::Ai::Chat::Config::MODEL }, created_at: created_at - 2.days
      )

      AiChatMessage.create!(
        company: company,
        employee: row_employee,
        content: questions[i % questions.length],
        conversation: conversation,
        language: language,
        role: :user,
        triage_status: status,
        labels: LABEL_SETS[i % LABEL_SETS.length],
        notes: NOTES[status],
        reviewed_by: reviewed ? reviewer_employee(reviewers[(company_index + i) % reviewers.length]) : nil,
        reviewed_at: reviewed ? created_at + 1.hour : nil,
        metadata: { "model" => ::Ai::Chat::Config::MODEL },
        created_at: created_at,
        updated_at: created_at
      )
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
