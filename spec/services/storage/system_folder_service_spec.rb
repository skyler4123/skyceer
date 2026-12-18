# frozen_string_literal: true

require "rails_helper"

RSpec.describe Storage::SystemFolderService do
  let(:company) { create(:company) }
  let(:employee) { create(:employee, company: company) }

  describe ".ensure!" do
    it "builds the system/<table>/<slot> tree for an employee avatar" do
      leaf = described_class.ensure!(company: company, owner: employee, attachment_name: "avatar")

      expect(leaf.name).to eq("avatar")
      expect(leaf.company).to eq(company)
      expect(leaf.system_managed?).to be true

      resource = leaf.parent
      expect(resource.name).to eq("employees")
      expect(resource.system_managed?).to be true

      root = resource.parent
      expect(root.name).to eq(STORAGE_SYSTEM_ROOT_NAME)
      expect(root.parent_id).to be_nil
      expect(root.system_managed?).to be true
    end

    it "is idempotent and returns the same leaf folder" do
      first = described_class.ensure!(company: company, owner: employee, attachment_name: "images")
      second = nil

      expect {
        second = described_class.ensure!(company: company, owner: employee, attachment_name: "images")
      }.not_to change(Folder, :count)

      expect(second.id).to eq(first.id)
    end

    it "isolates the tree per company" do
      other_company = create(:company)
      other_employee = create(:employee, company: other_company)

      mine = described_class.ensure!(company: company, owner: employee, attachment_name: "avatar")
      theirs = described_class.ensure!(company: other_company, owner: other_employee, attachment_name: "avatar")

      expect(mine.id).not_to eq(theirs.id)
      expect(mine.parent.parent.id).not_to eq(theirs.parent.parent.id)
      expect(mine.parent.parent.company_id).to eq(company.id)
      expect(theirs.parent.parent.company_id).to eq(other_company.id)
    end

    it "uses the owner's table name as the resource segment" do
      branch = create(:branch, company: company)
      leaf = described_class.ensure!(company: company, owner: branch, attachment_name: "images")

      expect(leaf.parent.name).to eq("branches")
      expect(leaf.name).to eq("images")
    end

    it "re-finds the winner when a concurrent create raises RecordNotUnique" do
      root = company.folders.find_by!(parent_id: nil, name: STORAGE_SYSTEM_ROOT_NAME)
      resource = Folder.find_by!(company: company, parent: root, name: "employees", system_managed: true)
      leaf = Folder.find_by!(company: company, parent: resource, name: "avatar", system_managed: true)

      miss_once = true
      allow(Folder).to receive(:find_by).and_wrap_original do |original, **kwargs|
        if kwargs[:name] == "avatar" && miss_once
          miss_once = false
          nil
        else
          original.call(**kwargs)
        end
      end
      allow(Folder).to receive(:create!).and_raise(ActiveRecord::RecordNotUnique, "duplicate key")

      expect(described_class.ensure!(company: company, owner: employee, attachment_name: "avatar").id).to eq(leaf.id)
    end
  end

  describe ".company_for" do
    it "returns the owner's company" do
      expect(described_class.company_for(employee)).to eq(company)
    end

    it "returns nil for a company-less Customer" do
      expect(described_class.company_for(Customer.new)).to be_nil
    end
  end
end
