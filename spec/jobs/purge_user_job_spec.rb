# frozen_string_literal: true

require "rails_helper"

RSpec.describe PurgeUserJob, type: :job do
  let!(:user) { create(:user) }
  let!(:purge) { Users::AccountErasureService.schedule(user: user) }

  it "purges the user and completes the row" do
    described_class.perform_now(purge.id)

    expect(User.where(id: user.id)).to be_empty
    expect(purge.reload.status_completed?).to be(true)
    expect(purge.completed_at).to be_present
  end

  it "completes the row when the user is already gone" do
    UserMfaMethod.where(user_id: user.id).destroy_all
    user.destroy!

    expect { described_class.perform_now(purge.id) }.not_to raise_error
    expect(purge.reload.status_completed?).to be(true)
  end

  it "backs off and records the error when the purge fails" do
    purge.update!(status: :processing, locked_at: Time.current)
    allow(Users::AccountErasureService).to receive(:purge)
      .and_raise(Users::AccountErasureService::Error, "boom")

    described_class.perform_now(purge.id)

    expect(purge.reload.status_pending?).to be(true)
    expect(purge.attempts).to eq(1)
    expect(purge.next_attempt_at).to be_future
    expect(purge.locked_at).to be_nil
    expect(purge.last_error).to include("boom")
    expect(user.reload).to be_present
  end

  it "dead-letters after the maximum attempts" do
    purge.update!(status: :processing, attempts: described_class::MAX_ATTEMPTS - 1)
    allow(Users::AccountErasureService).to receive(:purge)
      .and_raise(Users::AccountErasureService::Error, "boom")

    described_class.perform_now(purge.id)

    expect(purge.reload.status_dead_letter?).to be(true)
    expect(purge.attempts).to eq(described_class::MAX_ATTEMPTS)
  end

  it "dead-letters through real eligibility drift instead of purging" do
    create(:company_order, user: user)
    purge.update!(status: :processing, attempts: described_class::MAX_ATTEMPTS - 1)

    described_class.perform_now(purge.id)

    expect(purge.reload.status_dead_letter?).to be(true)
    expect(purge.last_error).to include("orders")
    expect(user.reload).to be_present
  end

  it "ignores a missing purge row" do
    expect { described_class.perform_now(SecureRandom.uuid) }.not_to raise_error
  end
end
