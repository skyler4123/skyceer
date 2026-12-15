# frozen_string_literal: true

require "rails_helper"

RSpec.describe Admin::SystemAdminsService do
  before do
    stub_const("SYSTEM_SUPER_ADMIN_EMAILS", %w[boss@example.com missing@example.com conflict@example.com system_vn@system.com])
    stub_const("SYSTEM_ADMIN_EMAILS", %w[crew@example.com])
  end

  def create_user(email:, role:)
    User.create!(
      email: email, system_role: role, verified: true,
      password: "Password@12345", password_confirmation: "Password@12345",
      name: "Fake #{email}"
    )
  end

  let!(:boss) { create_user(email: "boss@example.com", role: :super_admin) }
  let!(:crew) { create_user(email: "crew@example.com", role: :admin) }
  let!(:system_user) { create_user(email: "system_vn@system.com", role: :super_admin) }
  # Conflict row: validation refuses creating a non-staff account with a
  # listed email, so create it under a placeholder and flip the email.
  let!(:conflict_user) do
    create_user(email: "placeholder@example.com", role: :company_owner)
      .tap { |user| user.update_columns(email: "conflict@example.com") }
  end
  # Off-list staff row: validation now blocks creating it, so flip the role
  # directly — this simulates a pre-existing grandfathered row (AUTH §9).
  let!(:former_staff) do
    create_user(email: "former@example.com", role: :company_employee)
      .tap { |user| user.update_columns(system_role: User.system_roles[:admin]) }
  end

  def row_for(email)
    described_class.new.call[:system_admins].find { |row| row[:email] == email }
  end

  it "lists allowlisted emails in list order, then off-list staff rows" do
    emails = described_class.new.call[:system_admins].map { |row| row[:email] }
    expect(emails).to eq(%w[boss@example.com missing@example.com conflict@example.com system_vn@system.com crew@example.com former@example.com])
  end

  it "marks a matching provisioned account active and resendable" do
    row = row_for("boss@example.com")
    expect(row[:id]).to eq(boss.id)
    expect(row[:status]).to eq("active")
    expect(row[:expected_role]).to eq("super_admin")
    expect(row[:actual_role]).to eq("super_admin")
    expect(row[:resend_available]).to be(true)
    expect(row[:resend_blocked_reason]).to be_nil
    expect(row[:created_at]).to be_present
  end

  it "marks a listed email with no account as not provisioned" do
    row = row_for("missing@example.com")
    expect(row[:id]).to be_nil
    expect(row[:status]).to eq("not_provisioned")
    expect(row[:actual_role]).to be_nil
    expect(row[:created_at]).to be_nil
    expect(row[:resend_available]).to be(false)
    expect(row[:resend_blocked_reason]).to eq("not_provisioned")
  end

  it "marks a listed email held by a non-staff account as a conflict" do
    row = row_for("conflict@example.com")
    expect(row[:status]).to eq("conflict")
    expect(row[:actual_role]).to eq("company_owner")
    expect(row[:resend_available]).to be(false)
    expect(row[:resend_blocked_reason]).to eq("conflict")
  end

  it "marks an off-list staff-role account as not authorized" do
    row = row_for("former@example.com")
    expect(row[:status]).to eq("not_authorized")
    expect(row[:expected_role]).to be_nil
    expect(row[:actual_role]).to eq("admin")
    expect(row[:resend_available]).to be(false)
    expect(row[:resend_blocked_reason]).to eq("not_authorized")
  end

  it "never offers resend for @system.com system accounts" do
    row = row_for("system_vn@system.com")
    expect(row[:status]).to eq("active")
    expect(row[:resend_available]).to be(false)
    expect(row[:resend_blocked_reason]).to eq("system_account")
  end

  it "counts every status over the full universe" do
    counts = described_class.new.call[:counts]
    expect(counts).to eq(
      "total" => 6, "active" => 3, "not_provisioned" => 1,
      "conflict" => 1, "not_authorized" => 1
    )
  end

  it "filters rows by status without changing counts" do
    result = described_class.new(status: "conflict").call
    expect(result[:system_admins].map { |row| row[:email] }).to eq([ "conflict@example.com" ])
    expect(result[:counts]["total"]).to eq(6)
  end

  it "treats an unknown status filter as all" do
    result = described_class.new(status: "bogus").call
    expect(result[:system_admins].size).to eq(6)
  end

  describe ".resend_blocked_reason" do
    it "allows a provisioned staff account" do
      expect(described_class.resend_blocked_reason(boss)).to be_nil
    end

    it "blocks a non-staff account" do
      expect(described_class.resend_blocked_reason(conflict_user)).to eq(:not_active)
    end

    it "blocks an off-list staff-role account" do
      expect(described_class.resend_blocked_reason(former_staff.reload)).to eq(:not_active)
    end

    it "blocks a @system.com system account" do
      expect(described_class.resend_blocked_reason(system_user)).to eq(:system_account)
    end
  end
end
