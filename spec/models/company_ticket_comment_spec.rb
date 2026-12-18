require "rails_helper"

RSpec.describe CompanyTicketComment do
  let(:company) { create(:company) }
  let(:employee) { create(:employee, company: company) }
  let(:admin_user) { create(:user, :admin) }
  let!(:system_record) { System.find_or_create_by!(code: "system_global") { |s| s.name = "Spec System" } }
  let(:system_employee) { Employees::CreateSystemEmployeeService.call(user: admin_user) }
  let(:ticket) { CompanyTicket.create!(company: company, employee: employee, name: "VPN broken") }

  describe "validations" do
    it "requires message and an employee author" do
      expect(CompanyTicketComment.new(company_ticket: ticket)).not_to be_valid
      expect(CompanyTicketComment.new(company: company, company_ticket: ticket,
        employee: employee, message: "")).not_to be_valid
      expect(CompanyTicketComment.new(company: company, company_ticket: ticket,
        employee: employee, message: "hello")).to be_valid
    end

    it "accepts a system employee author (platform staff)" do
      comment = CompanyTicketComment.new(company: company, company_ticket: ticket,
        employee: system_employee, message: "looking into it")
      expect(comment).to be_valid
    end

    it "rejects an employee from another company" do
      other_employee = create(:employee, company: create(:company))
      comment = CompanyTicketComment.new(company: company, company_ticket: ticket,
        employee: other_employee, message: "hi")
      expect(comment).not_to be_valid
    end

    it "rejects a ticket from another company" do
      other_company = create(:company)
      other_employee = create(:employee, company: other_company)
      other_ticket = CompanyTicket.create!(company: other_company,
        employee: other_employee, name: "x")
      comment = CompanyTicketComment.new(company: company, company_ticket: other_ticket,
        employee: employee, message: "hi")
      expect(comment).not_to be_valid
    end
  end

  describe "author deletion" do
    it "blocks hard-deleting an employee author while comments exist" do
      CompanyTicketComment.create_for!(ticket: ticket, employee: employee, message: "hi")

      expect(employee.destroy).to be(false)
      expect(CompanyTicketComment.count).to eq(1)
    end

    it "blocks hard-deleting a system employee author while comments exist" do
      CompanyTicketComment.create_for!(ticket: ticket, employee: system_employee, message: "hi")

      expect(system_employee.destroy).to be(false)
      expect(CompanyTicketComment.count).to eq(1)
    end
  end

  describe ".create_for!" do
    it "derives company from the ticket and logs the comment" do
      comment = CompanyTicketComment.create_for!(ticket: ticket, employee: employee, message: "any update?")

      expect(comment.company).to eq(company)
      expect(ticket.ticket_logs.commented.count).to eq(1)
    end

    it "stamps first_responded_at on the first system employee comment only" do
      expect(ticket.first_responded_at).to be_nil

      CompanyTicketComment.create_for!(ticket: ticket, employee: employee, message: "bump")
      expect(ticket.reload.first_responded_at).to be_nil

      CompanyTicketComment.create_for!(ticket: ticket, employee: system_employee, message: "on it")
      first = ticket.reload.first_responded_at
      expect(first).to be_present

      CompanyTicketComment.create_for!(ticket: ticket, employee: system_employee, message: "update")
      expect(ticket.reload.first_responded_at).to eq(first)
    end
  end

  describe "attachments" do
    let!(:folder) { Folder.create!(company: company, name: "Comment Specs") }

    def build_comment(message: "see attached")
      CompanyTicketComment.new(company: company, company_ticket: ticket,
        employee: employee, message: message)
    end

    def attach_image(comment, io: StringIO.new("fake png"), filename: "shot.png", content_type: "image/png")
      sf = comment.build_image(company: company, folder: folder, attachment_name: "image")
      sf.file.attach(io: io, filename: filename, content_type: content_type)
      comment
    end

    def attach_comment_file(comment, io: StringIO.new("x"), filename: "report.xlsx",
                            content_type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")
      sf = comment.build_file(company: company, folder: folder, attachment_name: "file")
      sf.file.attach(io: io, filename: filename, content_type: content_type)
      comment
    end

    it "is valid with no attachments" do
      expect(build_comment).to be_valid
    end

    it "accepts a png image up to 2MB" do
      expect(attach_image(build_comment)).to be_valid
    end

    it "accepts a jpeg image" do
      expect(attach_image(build_comment, filename: "shot.jpg", content_type: "image/jpeg")).to be_valid
    end

    it "rejects non-png/jpeg images" do
      expect(attach_image(build_comment, filename: "anim.gif", content_type: "image/gif")).not_to be_valid
    end

    it "rejects images over 2MB" do
      comment = attach_image(build_comment(message: "huge shot"), io: StringIO.new("x" * (2.megabytes + 1)),
        filename: "huge.png", content_type: "image/png")
      expect(comment).not_to be_valid
    end

    it "accepts an excel file up to 1MB" do
      comment = attach_comment_file(build_comment, io: StringIO.new("x" * 1.megabyte))
      expect(comment).to be_valid
    end

    it "rejects non-excel files" do
      comment = attach_comment_file(build_comment, io: StringIO.new("%PDF"), filename: "doc.pdf",
        content_type: "application/pdf")
      expect(comment).not_to be_valid
    end

    it "rejects excel files over 1MB" do
      comment = attach_comment_file(build_comment(message: "heavy sheet"), io: StringIO.new("x" * (1.megabyte + 1)),
        filename: "heavy.xlsx")
      expect(comment).not_to be_valid
    end

    it "rejects executable content types" do
      comment = attach_comment_file(build_comment, io: StringIO.new("MZ fake binary"), filename: "run.exe",
        content_type: "application/x-msdownload")
      expect(comment).not_to be_valid
    end

    it "rejects having both an image and a file" do
      comment = attach_image(build_comment(message: "both"))
      attach_comment_file(comment, filename: "r.xlsx")
      expect(comment).not_to be_valid
      expect(comment.errors[:base].join).to match(/either.*or/i)
    end

    it "routes create_for! files by content type" do
      image = CompanyTicketComment.create_for!(
        ticket: ticket, employee: employee, message: "shot",
        files: [ { io: StringIO.new("fake png"), filename: "shot.png", content_type: "image/png" } ]
      )
      expect(image.reload.image).to be_present
      expect(image.image.attachment_name).to eq("image")
      expect(image.file).to be_nil
      expect(image.image.folder.name).to eq("image")
      expect(image.image.folder.parent.name).to eq("company_ticket_comments")
      expect(image.image.folder.parent.parent.name).to eq(STORAGE_SYSTEM_ROOT_NAME)

      sheet = CompanyTicketComment.create_for!(
        ticket: ticket, employee: employee, message: "sheet",
        files: [ { io: StringIO.new("x"), filename: "r.xlsx",
          content_type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" } ]
      )
      expect(sheet.reload.file).to be_present
      expect(sheet.file.attachment_name).to eq("file")
      expect(sheet.image).to be_nil
    end

    it "rejects a GIF image through create_for! and rolls back the comment" do
      expect {
        CompanyTicketComment.create_for!(
          ticket: ticket, employee: employee, message: "gif",
          files: [ { io: StringIO.new("fake gif"), filename: "anim.gif", content_type: "image/gif" } ]
        )
      }.to raise_error(ActiveRecord::RecordInvalid, /PNG or JPEG/)
      expect(ticket.ticket_comments.where(message: "gif")).to be_empty
    end

    it "rejects a PDF file through create_for! and attaches nothing" do
      expect {
        CompanyTicketComment.create_for!(
          ticket: ticket, employee: employee, message: "pdf",
          files: [ { io: StringIO.new("%PDF"), filename: "doc.pdf", content_type: "application/pdf" } ]
        )
      }.to raise_error(ActiveRecord::RecordInvalid, /Excel/)
      expect(ticket.ticket_comments.where(message: "pdf")).to be_empty
    end

    it "rejects a StoredFile-disallowed type and leaves no StoredFile or blob" do
      comment = CompanyTicketComment.create_for!(ticket: ticket, employee: employee, message: "base")
      before_stored = StoredFile.count
      before_blobs = ActiveStorage::Blob.count

      expect {
        comment.attach_routed({ io: StringIO.new("MZ fake"), filename: "run.exe", content_type: "application/x-msdownload" })
      }.to raise_error(ActiveRecord::RecordInvalid)

      expect(StoredFile.count).to eq(before_stored)
      expect(ActiveStorage::Blob.count).to eq(before_blobs)
      expect(comment.reload.image).to be_nil
      expect(comment.file).to be_nil
    end

    it "rejects a second attachment routed into an occupied slot" do
      comment = CompanyTicketComment.create_for!(
        ticket: ticket, employee: employee, message: "one file",
        files: [ { io: StringIO.new("fake png"), filename: "shot.png", content_type: "image/png" } ]
      )

      expect {
        comment.attach_routed({ io: StringIO.new("x"), filename: "r.xlsx",
          content_type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" })
      }.to raise_error(ActiveRecord::RecordInvalid, /Cannot attach both/)
      expect(comment.reload.file).to be_nil
    end

    it "serves a display variant capped at 800px for large images" do
      path = Rails.root.join("faker/images/randoms/567-500x1000.jpg")
      comment = CompanyTicketComment.create_for!(
        ticket: ticket, employee: employee, message: "big screenshot",
        files: [ File.open(path) ]
      )

      variant = comment.reload.image.file.variant(:display).processed
      image = MiniMagick::Image.open(ActiveStorage::Blob.service.path_for(variant.key))
      expect(image.width).to be <= 800
      expect(image.height).to be <= 800
    end
  end
end
