# frozen_string_literal: true

require "rails_helper"

# Solid Queue claims jobs by numeric priority within a queue (lower first;
# app jobs default to 0). Sync jobs declare tiers via queue_with_priority
# from JOB_PRIORITIES so migration work only fills spare capacity: erasure
# cleanups ahead of lifecycle ops, bulk copies last.
RSpec.describe "storage sync job priority", type: :job do
  {
    StorageReplicas::SyncJob => :low,
    StorageReplicas::CleanupJob => :high,
    StorageCampaigns::AuditJob => :normal,
    StorageCampaigns::PromoteJob => :normal,
    StorageCampaigns::PurgeJob => :normal,
    StorageCampaigns::RollbackJob => :normal
  }.each do |job_class, tier|
    it "#{job_class} runs on the storage_sync queue at the #{tier} tier" do
      expect(job_class.queue_name).to eq("storage_sync")
      expect(job_class.priority).to eq(JOB_PRIORITIES[tier])
    end
  end

  it "wires the class priority into enqueued jobs" do
    expect(StorageReplicas::SyncJob.new("replica-id").priority).to eq(JOB_PRIORITIES[:low])
    expect(StorageReplicas::CleanupJob.new.priority).to eq(JOB_PRIORITIES[:high])
  end

  it "keeps every sync tier behind normal app jobs (priority 0)" do
    [ JOB_PRIORITIES[:high], JOB_PRIORITIES[:normal], JOB_PRIORITIES[:low] ].each do |value|
      expect(value).to be > JOB_PRIORITIES[:critical]
    end
  end

  it "defines strictly ascending tiers" do
    values = JOB_PRIORITIES.values
    expect(values).to eq(values.sort.uniq)
  end
end
