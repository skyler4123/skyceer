# frozen_string_literal: true

require "rails_helper"

RSpec.describe PurgeUsers::DueSweeperJob, type: :job do
  def create_purge!(purge_at:, status: :pending, **attrs)
    PurgeUser.create!(user: create(:user), purge_at: purge_at, status: status, **attrs)
  end

  it "enqueues a purge job for due pending rows only", :active_job do
    due = create_purge!(purge_at: 1.hour.ago)
    create_purge!(purge_at: 1.day.from_now)
    create_purge!(purge_at: 1.hour.ago, status: :cancelled)
    create_purge!(purge_at: 1.hour.ago, next_attempt_at: 1.hour.from_now)

    expect { described_class.perform_now }
      .to have_enqueued_job(PurgeUserJob).with(due.id).exactly(:once)

    expect(due.reload.status_processing?).to be(true)
    expect(due.locked_at).to be_present
  end

  it "does not enqueue rows already being processed", :active_job do
    create_purge!(purge_at: 1.hour.ago, status: :processing, locked_at: 1.minute.ago)

    expect { described_class.perform_now }.not_to have_enqueued_job(PurgeUserJob)
  end

  it "resets stale processing rows back to pending", :active_job do
    stale = create_purge!(purge_at: 1.day.from_now, status: :processing, locked_at: 2.hours.ago)

    described_class.perform_now

    expect(stale.reload.status_pending?).to be(true)
    expect(stale.locked_at).to be_nil
  end

  it "sends the reminder mail once when the purge is within 7 days", :active_job do
    purge = create_purge!(purge_at: 6.days.from_now)

    expect { described_class.perform_now }
      .to have_enqueued_mail(UserMailer, :account_deletion_reminder)
    expect(purge.reload.reminder_sent_at).to be_present

    expect { described_class.perform_now }
      .not_to have_enqueued_mail(UserMailer, :account_deletion_reminder)
  end

  it "does not send reminders for purges further than 7 days out", :active_job do
    create_purge!(purge_at: 20.days.from_now)

    expect { described_class.perform_now }
      .not_to have_enqueued_mail(UserMailer, :account_deletion_reminder)
  end
end
