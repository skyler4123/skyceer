require "rails_helper"

RSpec.describe Seed::DemoService do
  describe ".run!" do
    it "runs the guard, reset, global repair, and demo body in order" do
      calls = []
      allow(Seed::EnvironmentGuard).to receive(:ensure_allowed!) { calls << :guard }
      allow(Seed::ResetService).to receive(:call) { calls << :reset }
      allow(Seed::Global::Seeder).to receive(:ensure_all!) { calls << :global }
      allow(described_class).to receive(:seed_demo_data!) { calls << :demo }
      allow(described_class).to receive(:count_summary)

      described_class.run!

      expect(calls).to eq(%i[guard reset global demo])
    end

    it "stops before reset when the environment guard rejects the run" do
      allow(Seed::EnvironmentGuard).to receive(:ensure_allowed!).and_raise(Seed::EnvironmentGuard::Error)
      expect(Seed::ResetService).not_to receive(:call)

      expect { described_class.run! }.to raise_error(Seed::EnvironmentGuard::Error)
    end
  end
end
