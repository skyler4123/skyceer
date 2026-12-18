# frozen_string_literal: true

require "rails_helper"

RSpec.describe Storage::AttachService do
  let(:company) { create(:company) }
  let(:employee) { create(:employee, company: company) }
  let(:branch) { create(:branch, company: company) }

  def jpeg(filename: "avatar.jpg")
    upload_hash(File.binread(Rails.root.join("faker/images/randoms/685-200x200.jpg")),
      filename: filename, content_type: "image/jpeg")
  end

  def png(filename: "photo.png")
    upload_hash(png_bytes, filename: filename, content_type: "image/png")
  end

  def pdf(filename: "doc.pdf")
    upload_hash("%PDF-1.4", filename: filename, content_type: "application/pdf")
  end

  describe ".call success" do
    it "persists a has_one slot in the hidden system folder with attachable metadata" do
      records = described_class.call(owner: employee, attachment_name: "avatar", files: [ jpeg ])

      expect(records.size).to eq(1)
      sf = records.first
      expect(sf).to be_persisted
      expect(sf.attachable).to eq(employee)
      expect(sf.attachment_name).to eq("avatar")
      expect(sf.company).to eq(company)
      expect(sf.folder.system_managed?).to be true
      expect(sf.folder.name).to eq("avatar")
      expect(sf.folder.parent.name).to eq("employees")
      expect(sf.folder.parent.parent.name).to eq(STORAGE_SYSTEM_ROOT_NAME)
      expect(sf.file).to be_attached
      expect(employee.reload.avatar.id).to eq(sf.id)
    end

    it "persists multiple files into a has_many slot" do
      records = described_class.call(owner: branch, attachment_name: "images", files: [ png(filename: "one.png"), png(filename: "two.png") ])

      expect(records.size).to eq(2)
      expect(branch.reload.images.pluck(:id)).to match_array(records.map(&:id))
      expect(records.map(&:attachment_name).uniq).to eq([ "images" ])
      expect(records.first.folder.name).to eq("images")
    end

    it "replaces the previous has_one record only after a successful commit" do
      old = described_class.call(owner: employee, attachment_name: "avatar", files: [ jpeg ]).first

      replacement = nil
      expect {
        replacement = described_class.call(owner: employee, attachment_name: "avatar",
          files: [ jpeg(filename: "new.jpg") ], replace: true).first
      }.to change(StoredFile, :count).by(0)

      expect(StoredFile.exists?(old.id)).to be false
      expect(employee.reload.avatar.id).to eq(replacement.id)
    end

    it "replaces the previous avatar with new content" do
      old = described_class.call(owner: employee, attachment_name: "avatar", files: [ jpeg ]).first
      new_record = described_class.call(owner: employee, attachment_name: "avatar",
        files: [ png(filename: "new.png") ], replace: true).first

      expect(StoredFile.exists?(old.id)).to be false
      expect(employee.reload.avatar.id).to eq(new_record.id)
      expect(new_record.name).to eq("new.png")
    end
  end

  describe ".call failures" do
    it "raises RecordInvalid for an invalid candidate and persists no file" do
      employee
      before_count = StoredFile.count
      expect {
        described_class.call(owner: employee, attachment_name: "avatar",
          files: [ upload_hash("#!/bin/sh", filename: "run.sh", content_type: "application/x-sh") ])
      }.to raise_error(ActiveRecord::RecordInvalid)
      expect(StoredFile.count).to eq(before_count)
      expect(employee.reload.avatar).to be_nil
    end

    it "rejects oversized avatars through the owner validation and keeps the old avatar" do
      old = described_class.call(owner: employee, attachment_name: "avatar", files: [ jpeg ]).first
      big = upload_hash("a" * (AVATAR_MAX_FILE_SIZE + 1), filename: "big.jpg", content_type: "image/jpeg")

      expect {
        described_class.call(owner: employee, attachment_name: "avatar", files: [ big ], replace: true)
      }.to raise_error(ActiveRecord::RecordInvalid, /too big/i)

      expect(StoredFile.exists?(old.id)).to be true
      expect(employee.reload.avatar.id).to eq(old.id)
    end

    it "rejects a non JPEG/PNG avatar and keeps the old avatar" do
      old = described_class.call(owner: employee, attachment_name: "avatar", files: [ jpeg ]).first

      expect {
        described_class.call(owner: employee, attachment_name: "avatar",
          files: [ pdf(filename: "report.pdf") ], replace: true)
      }.to raise_error(ActiveRecord::RecordInvalid)

      expect(StoredFile.exists?(old.id)).to be true
      expect(employee.reload.avatar.id).to eq(old.id)
    end

    it "validates every candidate before saving any, so an invalid second of three persists none" do
      branch
      before_count = StoredFile.count
      files = [
        png(filename: "one.png"),
        upload_hash("plain", filename: "notes.txt", content_type: "text/plain"),
        png(filename: "three.png")
      ]

      expect {
        described_class.call(owner: branch, attachment_name: "images", files: files)
      }.to raise_error(ActiveRecord::RecordInvalid) { |error|
        expect(error.record.errors.full_messages.join).to match(/JPEG, PNG, or GIF/i)
      }

      expect(StoredFile.count).to eq(before_count)
      expect(branch.reload.images).to be_empty
    end

    it "discards the StoredFile when the storage upload raises" do
      employee
      before_count = StoredFile.count
      allow_any_instance_of(ActiveStorage::Service::DiskService).to receive(:upload)
        .and_raise(StandardError, "storage unavailable")

      expect {
        described_class.call(owner: employee, attachment_name: "avatar", files: [ jpeg ])
      }.to raise_error(ActiveRecord::RecordInvalid, /upload failed/i)

      expect(StoredFile.count).to eq(before_count)
      expect(employee.reload.avatar).to be_nil
    end

    it "leaves the previous avatar intact when the replacement upload fails" do
      old = described_class.call(owner: employee, attachment_name: "avatar", files: [ jpeg ]).first
      allow_any_instance_of(ActiveStorage::Service::DiskService).to receive(:upload)
        .and_raise(StandardError, "storage unavailable")

      expect {
        described_class.call(owner: employee, attachment_name: "avatar",
          files: [ jpeg(filename: "new.jpg") ], replace: true)
      }.to raise_error(ActiveRecord::RecordInvalid, /upload failed/i)

      expect(StoredFile.exists?(old.id)).to be true
      expect(employee.reload.avatar.id).to eq(old.id)
    end

    it "raises RecordInvalid for a company-less Customer and persists nothing" do
      customer = Customer.new
      before_count = StoredFile.count

      expect {
        described_class.call(owner: customer, attachment_name: "images", files: [ png ])
      }.to raise_error(ActiveRecord::RecordInvalid) { |error|
        expect(error.record.errors[:company].join).to match(/required/i)
      }
      expect(StoredFile.count).to eq(before_count)
    end

    it "raises ArgumentError for an owner class without the slot" do
      expect {
        described_class.call(owner: employee, attachment_name: "not_a_slot", files: [ png ])
      }.to raise_error(ArgumentError, /no not_a_slot StoredFile slot/)
    end
  end
end
