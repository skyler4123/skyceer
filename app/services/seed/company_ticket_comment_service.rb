class Seed::CompanyTicketCommentService
  def self.new(
    company:,
    company_ticket:,
    employee:,
    message: "Seeded comment"
  )
    raise "Cannot create comment: No ticket or employee provided." if company_ticket.nil? || employee.nil?

    CompanyTicketComment.new(
      company: company,
      company_ticket: company_ticket,
      employee: employee,
      message: message
    )
  end

  def self.create(...)
    comment = new(...)
    comment.save!
    comment
  end
end
