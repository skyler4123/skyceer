require "rails_helper"

RSpec.describe TicketComment, type: :model do
  describe "associations" do
    it { should belong_to(:company) }
    it { should belong_to(:ticket) }
    it { should belong_to(:employee) }
  end

  describe "validations" do
    it { should validate_presence_of(:message) }
  end

  it "records a TicketLog on create" do
    company = create(:company)
    employee = create(:employee, company: company)
    category = Seed::CategoryService.find_or_create_for(company: company, resource_name: "tickets")
    ticket = create(:ticket, company: company, category: category, name: "Fix printer", employee: employee, created_by_employee: employee)
    before_count = ticket.ticket_logs.count
    TicketComment.create_for!(ticket: ticket, employee: employee, message: "Working on it")
    expect(ticket.ticket_logs.count).to eq(before_count + 1)
  end

  describe "attachments" do
    let(:company) { create(:company) }
    let(:employee) { create(:employee, company: company) }
    let(:category) { Seed::CategoryService.find_or_create_for(company: company, resource_name: "tickets") }
    let(:ticket) do
      create(:ticket, company: company, category: category, name: "Fix printer",
        employee: employee, created_by_employee: employee)
    end

    it "accepts a GIF image owner-wise (no owner type limit) and stores it in the system tree" do
      comment = TicketComment.create_for!(
        ticket: ticket, employee: employee, message: "gif",
        files: [ { io: StringIO.new("fake gif"), filename: "anim.gif", content_type: "image/gif" } ]
      )

      expect(comment.reload.image).to be_present
      expect(comment.image.attachment_name).to eq("image")
      expect(comment.image.folder.name).to eq("image")
      expect(comment.image.folder.parent.name).to eq("ticket_comments")
      expect(comment.image.folder.parent.parent.name).to eq(STORAGE_SYSTEM_ROOT_NAME)
      expect(comment.file).to be_nil
    end

    it "accepts a PDF file owner-wise (no owner type limit)" do
      comment = TicketComment.create_for!(
        ticket: ticket, employee: employee, message: "pdf",
        files: [ { io: StringIO.new("%PDF-1.4"), filename: "doc.pdf", content_type: "application/pdf" } ]
      )

      expect(comment.reload.file).to be_present
      expect(comment.file.attachment_name).to eq("file")
      expect(comment.image).to be_nil
    end

    it "rejects a StoredFile-disallowed type through create_for! and rolls back the comment" do
      ticket
      before_comments = TicketComment.count
      before_stored = StoredFile.count

      expect {
        TicketComment.create_for!(
          ticket: ticket, employee: employee, message: "exe",
          files: [ { io: StringIO.new("MZ"), filename: "run.exe", content_type: "application/x-msdownload" } ]
        )
      }.to raise_error(ActiveRecord::RecordInvalid)

      expect(TicketComment.count).to eq(before_comments)
      expect(StoredFile.count).to eq(before_stored)
    end

    it "rejects more than one file routed to the same comment" do
      expect {
        TicketComment.create_for!(
          ticket: ticket, employee: employee, message: "two",
          files: [
            { io: StringIO.new("fake png"), filename: "one.png", content_type: "image/png" },
            { io: StringIO.new("%PDF"), filename: "two.pdf", content_type: "application/pdf" }
          ]
        )
      }.to raise_error(ActiveRecord::RecordInvalid, /Cannot attach both/)
      expect(ticket.ticket_comments.where(message: "two")).to be_empty
    end
  end
end
