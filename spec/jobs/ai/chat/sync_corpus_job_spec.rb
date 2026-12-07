# frozen_string_literal: true

require "rails_helper"

RSpec.describe Ai::Chat::SyncCorpusJob do
  include ActiveJob::TestHelper

  around do |example|
    original = ActiveJob::Base.queue_adapter
    ActiveJob::Base.queue_adapter = :test
    example.run
  ensure
    ActiveJob::Base.queue_adapter = original
  end

  it "enqueues on the default queue" do
    expect do
      described_class.perform_later("gemini")
    end.to have_enqueued_job(described_class).with("gemini").on_queue("default")
  end

  it "runs the sync service for the provider" do
    service = instance_double(Ai::Chat::SyncService, call: true)
    allow(Ai::Chat::SyncService).to receive(:new).with(provider: "gemini").and_return(service)

    described_class.perform_now("gemini")

    expect(service).to have_received(:call)
  end
end
