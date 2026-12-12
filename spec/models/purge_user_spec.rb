# frozen_string_literal: true

require "rails_helper"

RSpec.describe PurgeUser, type: :model do
  let!(:user) { create(:user) }

  describe "defaults" do
    it "snapshots the grace constant and derives purge_at from the column" do
      purge = described_class.create!(user: user)

      expect(purge.grace_period_days).to eq(ACCOUNT_DELETION_GRACE_DAYS)
      expect(purge.status_pending?).to be(true)
      expect(purge.purge_at).to be_within(1.second).of(purge.requested_at + ACCOUNT_DELETION_GRACE_DAYS.days)
    end

    it "derives purge_at from an explicit grace_period_days" do
      purge = described_class.create!(user: user, grace_period_days: 7)

      expect(purge.purge_at).to be_within(1.second).of(purge.requested_at + 7.days)
    end
  end

  describe "validations" do
    it "rejects a non-positive grace period" do
      purge = described_class.new(user: user, grace_period_days: 0)

      expect(purge).not_to be_valid
      expect(purge.errors[:grace_period_days]).to be_present
    end

    it "allows only one active purge per user" do
      described_class.create!(user: user)

      expect { described_class.create!(user: user) }.to raise_error(ActiveRecord::RecordInvalid)
    end

    it "allows a new purge after the previous one was cancelled" do
      first = described_class.create!(user: user)
      first.update!(status: :cancelled)

      expect { described_class.create!(user: user) }.not_to raise_error
    end
  end

  describe "scopes" do
    it "active includes pending and processing only" do
      pending = described_class.create!(user: user)
      processing = described_class.create!(user: create(:user))
      processing.update!(status: :processing)
      cancelled = described_class.create!(user: create(:user))
      cancelled.update!(status: :cancelled)

      expect(described_class.active).to contain_exactly(pending, processing)
    end

    it "due includes only pending rows past purge_at whose retry time has come" do
      due = described_class.create!(user: user, purge_at: 1.hour.ago)
      future = described_class.create!(user: create(:user), purge_at: 1.day.from_now)
      backing_off = described_class.create!(user: create(:user), purge_at: 1.hour.ago, next_attempt_at: 1.hour.from_now)
      processing = described_class.create!(user: create(:user), purge_at: 1.hour.ago)
      processing.update!(status: :processing)

      expect(described_class.due).to contain_exactly(due)
      expect(future).to be_present
      expect(backing_off).to be_present
    end
  end

  describe "#restorable?" do
    it "is true only for a pending purge before its deadline" do
      purge = described_class.create!(user: user)

      expect(purge.restorable?).to be(true)

      purge.update!(purge_at: 1.hour.ago)
      expect(purge.restorable?).to be(false)

      purge.update!(purge_at: 1.day.from_now, status: :cancelled)
      expect(purge.restorable?).to be(false)
    end
  end

  describe "restore token" do
    it "round-trips through find_by_token_for" do
      purge = described_class.create!(user: user)
      token = purge.generate_token_for(:account_restore)

      expect(described_class.find_by_token_for(:account_restore, token)).to eq(purge)
    end

    it "is invalidated when purge_at changes (token is bound to the schedule)" do
      purge = described_class.create!(user: user)
      token = purge.generate_token_for(:account_restore)
      purge.update!(purge_at: purge.purge_at + 1.day)

      expect(described_class.find_by_token_for(:account_restore, token)).to be_nil
    end
  end
end
