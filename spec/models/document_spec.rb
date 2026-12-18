# spec/models/document_spec.rb
require "rails_helper"

RSpec.describe Document, type: :model do
  let!(:company) { create(:company) }

  def build_doc(**attrs)
    Seed::DocumentService.new(
      company: company,
      name: "How to do something",
      **attrs
    )
  end

  def png_blob(i = 0)
    { io: StringIO.new("pngdata#{i}"), filename: "img#{i}.png", content_type: "image/png" }
  end

  def pdf_blob(i = 0)
    { io: StringIO.new("pdfdata#{i}"), filename: "file#{i}.pdf", content_type: "application/pdf" }
  end

  describe "validations" do
    it "requires a name" do
      doc = build_doc
      doc.name = nil
      expect(doc).not_to be_valid
    end

    it "rejects a duplicate name within the same company" do
      build_doc.save!
      dup = build_doc
      expect(dup).not_to be_valid
    end

    it "allows the same name in another company" do
      build_doc.save!
      other = Seed::DocumentService.new(company: create(:company), name: "How to do something")
      expect(other).to be_valid
    end

    it "rejects a name over 255 characters" do
      expect(build_doc(name: "a" * 256)).not_to be_valid
    end

    it "allows blank body_markdown" do
      expect(build_doc(body_markdown: nil)).to be_valid
    end

    it "accepts markdown body within limit" do
      expect(build_doc(body_markdown: "# Hello\n\nSome **bold** text")).to be_valid
    end

    it "rejects body_markdown over 100000 characters" do
      expect(build_doc(body_markdown: "a" * 100_001)).not_to be_valid
    end
  end

  describe "workflow_status" do
    it "exposes only draft/published/archived statuses" do
      expect(Document.workflow_statuses.keys).to contain_exactly("draft", "published", "archived")
      expect(Document.workflow_statuses).to eq({ "draft" => 0, "published" => 1, "archived" => 2 })
    end

    it "defaults new records to draft" do
      expect(Document.new.workflow_status).to eq("draft")
    end
  end

  describe "announcement scopes" do
    it "returns only published announcements" do
      announcement = build_doc(name: "Announcement A", business_type: :announcement, workflow_status: :published)
      announcement.save!
      build_doc(name: "Announcement B", business_type: :announcement, workflow_status: :draft).save!
      build_doc(name: "Policy A", business_type: :policy, workflow_status: :published).save!

      expect(Document.announcements.published).to contain_exactly(announcement)
    end
  end

  describe "image attachments" do
    let!(:folder) { Folder.create!(company: company, name: "Doc Spec Folder") }

    def add_attachment(doc, slot, blob)
      stored_file = doc.public_send(slot).build(
        company: company, folder: folder, attachable: doc, attachment_name: slot.to_s,
        name: blob[:filename]
      )
      stored_file.file.attach(**blob)
      stored_file
    end

    it "accepts up to 10 images" do
      doc = build_doc
      10.times { |i| add_attachment(doc, :images, png_blob(i)) }
      expect(doc).to be_valid
    end

    it "rejects an 11th image" do
      doc = build_doc
      11.times { |i| add_attachment(doc, :images, png_blob(i)) }
      expect(doc).not_to be_valid
    end

    it "rejects oversize images" do
      doc = build_doc
      add_attachment(doc, :images,
        { io: StringIO.new("a" * (1.megabyte + 1)),
          filename: "big.png",
          content_type: "image/png" }
      )
      expect(doc).not_to be_valid
    end

    it "rejects non-image types in the image slot" do
      doc = build_doc
      add_attachment(doc, :images,
        { io: StringIO.new("not an image"), filename: "evil.txt", content_type: "text/plain" }
      )
      expect(doc).not_to be_valid
    end

    describe "file attachments" do
      it "accepts up to 5 files" do
        doc = build_doc
        5.times { |i| add_attachment(doc, :files, pdf_blob(i)) }
        expect(doc).to be_valid
      end

      it "rejects a 6th file" do
        doc = build_doc
        6.times { |i| add_attachment(doc, :files, pdf_blob(i)) }
        expect(doc).not_to be_valid
      end

      it "rejects oversize files" do
        doc = build_doc
        add_attachment(doc, :files,
          { io: StringIO.new("a" * (5.megabytes + 1)),
            filename: "big.pdf",
            content_type: "application/pdf" }
        )
        expect(doc).not_to be_valid
      end

      it "rejects disallowed file types" do
        doc = build_doc
        add_attachment(doc, :files,
          { io: StringIO.new("#!/bin/sh"), filename: "run.sh", content_type: "application/x-sh" }
        )
        expect(doc).not_to be_valid
      end

      it "allows images and files together" do
        doc = build_doc
        add_attachment(doc, :images, png_blob(0))
        add_attachment(doc, :files, pdf_blob(0))
        expect(doc).to be_valid
      end

      it "persists appends through the attach service" do
        doc = build_doc.tap(&:save!)
        attach_slot(doc, :images, upload_hash("pngdata", filename: "one.png", content_type: "image/png"))
        attach_slot(doc, :images, upload_hash("pngdata2", filename: "two.png", content_type: "image/png"))

        expect(doc.reload.images.map(&:name)).to contain_exactly("one.png", "two.png")
        expect(doc.images.first.attachable).to eq(doc)
        expect(doc.images.first.attachment_name).to eq("images")
      end
    end
  end
end
