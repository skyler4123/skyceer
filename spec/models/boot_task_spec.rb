# frozen_string_literal: true

require "rails_helper"

RSpec.describe BootTask, type: :model do
  let(:instance_id) { "test-host-4242-00000000-0000-4000-8000-000000000001" }
  let(:quiet_logger) { Logger.new(IO::NULL) }

  around do |example|
    original_definitions = described_class.definitions
    example.run
  ensure
    described_class.definitions = original_definitions
  end

  def run_with(definitions, instance: instance_id)
    described_class.run_all(definitions: definitions, instance_id: instance, logger: quiet_logger)
  end

  describe "validations" do
    it "accepts a well-formed record" do
      record = described_class.new(name: "2026-12-19_example", status: :running, instance_id: instance_id)

      expect(record).to be_valid
    end

    it "rejects a blank name" do
      record = described_class.new(name: "", status: :running, instance_id: instance_id)

      expect(record).not_to be_valid
      expect(record.errors[:name]).to be_present
    end

    it "rejects a duplicate name" do
      described_class.create!(name: "2026-12-19_example", status: :running, instance_id: instance_id)
      duplicate = described_class.new(name: "2026-12-19_example", status: :running, instance_id: instance_id)

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:name]).to be_present
    end

    it "rejects a blank instance_id" do
      record = described_class.new(name: "2026-12-19_example", status: :running, instance_id: "")

      expect(record).not_to be_valid
      expect(record.errors[:instance_id]).to be_present
    end

    it "allows the same name in a different environment (replica)" do
      described_class.create!(name: "2026-12-19_example", environment: "development", status: :completed, instance_id: "dev-1")
      replica = described_class.new(name: "2026-12-19_example", environment: "production", status: :pending)

      expect(replica).to be_valid
    end
  end

  describe ".claim" do
    it "creates a running record stamped with the claiming instance" do
      record = described_class.claim(name: "2026-12-19_example", instance_id: instance_id)

      expect(record).to be_persisted
      expect(record.status_running?).to be(true)
      expect(record.instance_id).to eq(instance_id)
      expect(record.attempts).to eq(1)
      expect(record.started_at).to be_within(2.seconds).of(Time.current)
      expect(record.finished_at).to be_nil
    end

    it "returns nil and writes nothing when another instance claimed the name first" do
      first = described_class.claim(name: "2026-12-19_example", instance_id: instance_id)

      second = described_class.claim(name: "2026-12-19_example", instance_id: "other-host-99")

      expect(first).to be_persisted
      expect(second).to be_nil
      expect(described_class.where(name: "2026-12-19_example").count).to eq(1)
      expect(described_class.find_by(name: "2026-12-19_example").instance_id).to eq(instance_id)
    end

    it "fails loudly on a blank name and writes no row" do
      expect { described_class.claim(name: "", instance_id: instance_id) }
        .to raise_error(ActiveRecord::RecordInvalid)
      expect(described_class.count).to eq(0)
    end
  end

  describe ".define (registry)" do
    it "registers a block that run_all executes by default" do
      ran = []
      described_class.define("2026-12-19_example") { ran << :block }

      described_class.run_all(instance_id: instance_id, logger: quiet_logger)

      expect(ran).to eq([ :block ])
    end

    it "rejects a blank name" do
      expect { described_class.define("") { nil } }.to raise_error(ArgumentError)
    end

    it "rejects a missing block" do
      expect { described_class.define("2026-12-19_example") }.to raise_error(ArgumentError)
    end

    it "rejects an empty envs list" do
      expect { described_class.define("2026-12-19_example", envs: []) { nil } }
        .to raise_error(ArgumentError, /envs must not be empty/)
    end
  end

  describe "environment filter (envs:)" do
    it "skips a definition restricted to another environment and writes no row" do
      ran = []
      described_class.define("2026-12-19_dev_only", envs: [ :development ]) { ran << :block }

      described_class.run_all(instance_id: instance_id, logger: quiet_logger)

      expect(ran).to be_empty
      expect(described_class.where(name: "2026-12-19_dev_only").exists?).to be(false)
    end

    it "runs a definition whose envs include the current environment" do
      ran = []
      described_class.define("2026-12-19_multi_env", envs: [ :development, :test, :production ]) { ran << :block }

      described_class.run_all(instance_id: instance_id, logger: quiet_logger)

      expect(ran).to eq([ :block ])
      expect(described_class.find_by(name: "2026-12-19_multi_env").status_completed?).to be(true)
    end

    it "accepts a single environment as a symbol" do
      ran = []
      described_class.define("2026-12-19_test_only", envs: :test) { ran << :block }

      described_class.run_all(instance_id: instance_id, logger: quiet_logger)

      expect(ran).to eq([ :block ])
    end

    it "runs a definition without envs in every environment (default)" do
      ran = []
      described_class.define("2026-12-19_everywhere") { ran << :block }

      described_class.run_all(instance_id: instance_id, logger: quiet_logger)

      expect(ran).to eq([ :block ])
      expect(described_class.find_by(name: "2026-12-19_everywhere").status_completed?).to be(true)
    end
  end

  describe "registration (define creates the record)" do
    it "creates a pending record for the name when the define line runs" do
      described_class.define("2026-12-19_example") { nil }

      record = described_class.find_by(name: "2026-12-19_example")
      expect(record).to be_persisted
      expect(record.status_pending?).to be(true)
      expect(record.environment).to eq("test")
      expect(record.attempts).to eq(0)
      expect(record.instance_id).to be_nil
    end

    it "is idempotent: registering the same name twice keeps one row" do
      described_class.define("2026-12-19_example") { nil }
      described_class.define("2026-12-19_example") { nil }

      expect(described_class.where(name: "2026-12-19_example").count).to eq(1)
    end

    it "does not reset a terminal record when the name is registered again" do
      claimed = described_class.claim(name: "2026-12-19_example", instance_id: instance_id)
      claimed.mark_completed!

      described_class.define("2026-12-19_example") { nil }

      record = described_class.find_by(name: "2026-12-19_example")
      expect(record.status_completed?).to be(true)
      expect(record.instance_id).to eq(instance_id)
      expect(record.attempts).to eq(1)
    end

    it "creates no record when the current environment is not in envs" do
      described_class.define("2026-12-19_dev_only", envs: [ :development ]) { nil }

      expect(described_class.where(name: "2026-12-19_dev_only").exists?).to be(false)
    end

    it "claims the pre-registered pending record instead of creating a second row" do
      described_class.define("2026-12-19_example") { nil }
      pending_record = described_class.find_by(name: "2026-12-19_example")

      claimed = described_class.claim(name: "2026-12-19_example", instance_id: instance_id)

      expect(claimed.id).to eq(pending_record.id)
      expect(claimed.status_running?).to be(true)
      expect(described_class.where(name: "2026-12-19_example").count).to eq(1)
    end
  end

  describe "environment replicas" do
    it "keeps separate rows for the same name per environment, claimed independently" do
      dev = described_class.claim(name: "2026-12-19_example", instance_id: "dev-1", environment: "development")
      prod = described_class.claim(name: "2026-12-19_example", instance_id: "prod-1", environment: "production")

      expect(dev.environment).to eq("development")
      expect(prod.environment).to eq("production")
      expect(described_class.where(name: "2026-12-19_example").count).to eq(2)

      dev.mark_completed!
      expect(prod.reload.status_running?).to be(true)
      expect(described_class.claim(name: "2026-12-19_example", instance_id: "dev-2", environment: "development")).to be_nil
    end

    it "runs only the same-named definition matching the boot environment, per replica" do
      ran = []
      definitions = [
        [ "2026-12-19_example", -> { ran << :development }, [ :development ] ],
        [ "2026-12-19_example", -> { ran << :production }, [ :production ] ]
      ]

      described_class.run_all(definitions: definitions, instance_id: "prod-1", logger: quiet_logger, environment: "production")
      described_class.run_all(definitions: definitions, instance_id: "dev-1", logger: quiet_logger, environment: "development")

      expect(ran).to contain_exactly(:development, :production)
      expect(described_class.where(name: "2026-12-19_example").pluck(:environment)).to contain_exactly("development", "production")
      expect(described_class.where(name: "2026-12-19_example", environment: "production").first.status_completed?).to be(true)
    end

    it "updates only the current environment's replica for repeatable blocks" do
      definitions = [ [ "2026-12-19_demo_greeting", -> { nil }, nil, true ] ]

      2.times { described_class.run_all(definitions: definitions, instance_id: "prod-1", logger: quiet_logger, environment: "production") }

      expect(described_class.where(name: "2026-12-19_demo_greeting").count).to eq(1)
      record = described_class.find_by(name: "2026-12-19_demo_greeting")
      expect(record.environment).to eq("production")
      expect(record.attempts).to eq(2)
    end
  end

  describe "repeatable definitions (repeat: true)" do
    it "runs on every run_all call until removed from the registry" do
      ran = 0
      described_class.define("2026-12-19_demo_greeting", repeat: true) { ran += 1 }

      described_class.run_all(instance_id: instance_id, logger: quiet_logger)
      described_class.run_all(instance_id: instance_id, logger: quiet_logger)

      expect(ran).to eq(2)
    end

    it "creates a record at definition time and updates it on each run" do
      described_class.define("2026-12-19_demo_greeting", repeat: true) { nil }
      expect(described_class.find_by(name: "2026-12-19_demo_greeting").status_pending?).to be(true)

      2.times { described_class.run_all(instance_id: instance_id, logger: quiet_logger) }

      record = described_class.find_by(name: "2026-12-19_demo_greeting")
      expect(record.status_completed?).to be(true)
      expect(record.attempts).to eq(2)
      expect(record.instance_id).to eq(instance_id)
      expect(record.started_at).to be_present
      expect(record.finished_at).to be_present
      expect(record.last_error).to be_nil
    end

    it "runs again on the next boot even when the block raises, records the failure, and later definitions still run" do
      attempts = 0
      described_class.define("2026-12-19_demo_greeting", repeat: true) { attempts += 1; raise "boom" }
      described_class.define("2026-12-19_after") { nil }

      expect { described_class.run_all(instance_id: instance_id, logger: quiet_logger) }.not_to raise_error
      expect { described_class.run_all(instance_id: instance_id, logger: quiet_logger) }.not_to raise_error

      expect(attempts).to eq(2)
      demo = described_class.find_by(name: "2026-12-19_demo_greeting")
      expect(demo.attempts).to eq(2)
      expect(demo.status_failed?).to be(true)
      expect(demo.last_error).to include("RuntimeError", "boom")
      expect(described_class.find_by(name: "2026-12-19_after").status_completed?).to be(true)
    end

    it "does not stop a normal definition from claiming exactly once alongside it" do
      described_class.define("2026-12-19_demo_greeting", repeat: true) { nil }
      described_class.define("2026-12-19_normal") { nil }

      2.times { described_class.run_all(instance_id: instance_id, logger: quiet_logger) }

      expect(described_class.where(name: "2026-12-19_normal").count).to eq(1)
      expect(described_class.find_by(name: "2026-12-19_normal").status_completed?).to be(true)
      demo = described_class.find_by(name: "2026-12-19_demo_greeting")
      expect(demo).to be_persisted
      expect(demo.attempts).to eq(2)
      expect(demo.status_completed?).to be(true)
    end

    it "still respects the envs filter and creates no record outside it" do
      ran = []
      described_class.define("2026-12-19_demo_greeting", envs: [ :development ], repeat: true) { ran << :block }

      described_class.run_all(instance_id: instance_id, logger: quiet_logger)

      expect(ran).to be_empty
      expect(described_class.where(name: "2026-12-19_demo_greeting").exists?).to be(false)
    end
  end

  describe ".run_all" do
    it "runs a new block once and marks it completed" do
      ran = []

      run_with([ [ "2026-12-19_example", -> { ran << :block } ] ])

      record = described_class.find_by(name: "2026-12-19_example")
      expect(ran).to eq([ :block ])
      expect(record.status_completed?).to be(true)
      expect(record.instance_id).to eq(instance_id)
      expect(record.finished_at).to be_present
      expect(record.last_error).to be_nil
    end

    it "does not run a completed block again on the next boot" do
      ran = []
      definition = [ "2026-12-19_example", -> { ran << :block } ]
      run_with([ definition ])

      run_with([ definition ])

      expect(ran).to eq([ :block ])
    end

    it "skips a block another instance is currently running (busy)" do
      described_class.claim(name: "2026-12-19_example", instance_id: "other-host-99")
      ran = []

      run_with([ [ "2026-12-19_example", -> { ran << :block } ] ])

      record = described_class.find_by(name: "2026-12-19_example")
      expect(ran).to be_empty
      expect(record.instance_id).to eq("other-host-99")
      expect(record.status_running?).to be(true)
    end

    it "skips a previously failed block (terminal until renamed)" do
      record = described_class.claim(name: "2026-12-19_example", instance_id: "other-host-99")
      record.mark_failed!(RuntimeError.new("boom"))
      ran = []

      run_with([ [ "2026-12-19_example", -> { ran << :block } ] ])

      expect(ran).to be_empty
      expect(record.reload.status_failed?).to be(true)
    end

    it "marks a raising block failed, stores the error, and still runs the next definition" do
      definitions = [
        [ "2026-12-19_broken", -> { raise "boom" } ],
        [ "2026-12-19_after", -> { nil } ]
      ]

      expect { run_with(definitions) }.not_to raise_error

      broken = described_class.find_by(name: "2026-12-19_broken")
      follower = described_class.find_by(name: "2026-12-19_after")
      expect(broken.status_failed?).to be(true)
      expect(broken.last_error).to include("RuntimeError", "boom")
      expect(broken.finished_at).to be_present
      expect(follower.status_completed?).to be(true)
    end

    it "runs definitions in registration order" do
      order = []
      definitions = [
        [ "2026-12-19_first", -> { order << :first } ],
        [ "2026-12-19_second", -> { order << :second } ]
      ]

      run_with(definitions)

      expect(order).to eq([ :first, :second ])
    end

    it "runs the same logic again under a new name (rename to re-run)" do
      ran = 0
      block = -> { ran += 1 }

      run_with([ [ "2026-12-19_example", block ] ])
      run_with([ [ "2026-12-20_example_retry", block ] ])

      expect(ran).to eq(2)
      expect(described_class.where(status: :completed).count).to eq(2)
    end

    it "writes nothing when the registry is empty" do
      expect { run_with([]) }.not_to raise_error

      expect(described_class.count).to eq(0)
    end
  end

  describe "runner filter (run_on:)" do
    it "defaults to the web runner and runs on a web boot" do
      ran = []
      described_class.define("2026-12-19_example") { ran << :block }

      record = described_class.find_by(name: "2026-12-19_example")
      expect(record.runner_type).to eq("web")
      expect(record.runner_type_web?).to be(true)

      described_class.run_all(instance_id: instance_id, logger: quiet_logger, runner_type: :web)

      expect(ran).to eq([ :block ])
      expect(record.reload.status_completed?).to be(true)
    end

    it "creates a pending job-runner record at definition time and completes it on a job boot" do
      ran = []
      described_class.define("2026-12-19_job_only", run_on: :job) { ran << :block }

      record = described_class.find_by(name: "2026-12-19_job_only")
      expect(record).to be_persisted
      expect(record.status_pending?).to be(true)
      expect(record.runner_type_job?).to be(true)

      described_class.run_all(instance_id: instance_id, logger: quiet_logger, runner_type: :job)

      expect(ran).to eq([ :block ])
      expect(record.reload.status_completed?).to be(true)
      expect(record.runner_type).to eq("job")
    end

    it "skips a job-runner definition on a web boot, leaving the row pending and untouched" do
      ran = []
      described_class.define("2026-12-19_job_only", run_on: :job) { ran << :block }

      described_class.run_all(instance_id: instance_id, logger: quiet_logger, runner_type: :web)

      record = described_class.find_by(name: "2026-12-19_job_only")
      expect(ran).to be_empty
      expect(record.status_pending?).to be(true)
      expect(record.attempts).to eq(0)
      expect(record.instance_id).to be_nil
    end

    it "accepts run_on given as a string" do
      described_class.define("2026-12-19_job_only", run_on: "job") { nil }

      expect(described_class.find_by(name: "2026-12-19_job_only").runner_type_job?).to be(true)
    end

    it "runs an any-runner definition exactly once across fleets (job boots first)" do
      ran = []
      described_class.define("2026-12-19_anywhere", run_on: :any) { ran << :block }

      described_class.run_all(instance_id: "job-1", logger: quiet_logger, runner_type: :job)
      described_class.run_all(instance_id: "web-1", logger: quiet_logger, runner_type: :web)

      record = described_class.find_by(name: "2026-12-19_anywhere")
      expect(ran).to eq([ :block ])
      expect(record.status_completed?).to be(true)
      expect(record.instance_id).to eq("job-1")
      expect(record.attempts).to eq(1)
    end

    it "runs an any-runner definition exactly once across fleets (web boots first)" do
      ran = []
      described_class.define("2026-12-19_anywhere", run_on: :any) { ran << :block }

      described_class.run_all(instance_id: "web-1", logger: quiet_logger, runner_type: :web)
      described_class.run_all(instance_id: "job-1", logger: quiet_logger, runner_type: :job)

      record = described_class.find_by(name: "2026-12-19_anywhere")
      expect(ran).to eq([ :block ])
      expect(record.status_completed?).to be(true)
      expect(record.instance_id).to eq("web-1")
      expect(record.attempts).to eq(1)
    end

    it "rejects an unknown run_on value and writes no row" do
      expect { described_class.define("2026-12-19_example", run_on: :banana) { nil } }
        .to raise_error(ArgumentError, /run_on/)
      expect(described_class.where(name: "2026-12-19_example").exists?).to be(false)
    end

    it "rejects a nil run_on and writes no row" do
      expect { described_class.define("2026-12-19_example", run_on: nil) { nil } }
        .to raise_error(ArgumentError, /run_on/)
      expect(described_class.where(name: "2026-12-19_example").exists?).to be(false)
    end

    it "rejects an empty run_on and writes no row" do
      expect { described_class.define("2026-12-19_example", run_on: []) { nil } }
        .to raise_error(ArgumentError, /run_on/)
      expect(described_class.where(name: "2026-12-19_example").exists?).to be(false)
    end

    it "updates a pending row's runner_type when the name is redefined with a different run_on" do
      described_class.define("2026-12-19_example", run_on: :web) { nil }
      described_class.define("2026-12-19_example", run_on: :job) { nil }

      record = described_class.find_by(name: "2026-12-19_example")
      expect(record.runner_type_job?).to be(true)
      expect(record.status_pending?).to be(true)
    end

    it "does not change a terminal row's runner_type when the name is redefined" do
      claimed = described_class.claim(name: "2026-12-19_example", instance_id: instance_id)
      claimed.mark_completed!

      described_class.define("2026-12-19_example", run_on: :job) { nil }

      record = described_class.find_by(name: "2026-12-19_example")
      expect(record.runner_type_web?).to be(true)
      expect(record.status_completed?).to be(true)
    end

    it "runs a repeatable job-runner block on every job boot and never on a web boot" do
      ran = 0
      described_class.define("2026-12-19_job_pulse", run_on: :job, repeat: true) { ran += 1 }

      2.times { described_class.run_all(instance_id: "job-1", logger: quiet_logger, runner_type: :job) }
      described_class.run_all(instance_id: "web-1", logger: quiet_logger, runner_type: :web)

      record = described_class.find_by(name: "2026-12-19_job_pulse")
      expect(ran).to eq(2)
      expect(record.attempts).to eq(2)
      expect(record.runner_type_job?).to be(true)
    end

    it "runs a repeatable any-runner block on every boot of either fleet, accumulating attempts on one row" do
      ran = 0
      described_class.define("2026-12-19_pulse", run_on: :any, repeat: true) { ran += 1 }

      described_class.run_all(instance_id: "web-1", logger: quiet_logger, runner_type: :web)
      described_class.run_all(instance_id: "job-1", logger: quiet_logger, runner_type: :job)
      described_class.run_all(instance_id: "web-2", logger: quiet_logger, runner_type: :web)

      record = described_class.find_by(name: "2026-12-19_pulse")
      expect(ran).to eq(3)
      expect(record.attempts).to eq(3)
      expect(record.runner_type_any?).to be(true)
      expect(record.instance_id).to eq("web-2")
    end

    it "applies both filters: a job-runner block in the wrong environment does not run on a job boot" do
      ran = []
      described_class.define("2026-12-19_dev_job", envs: [ :development ], run_on: :job) { ran << :block }

      described_class.run_all(instance_id: "job-1", logger: quiet_logger, runner_type: :job)

      expect(ran).to be_empty
      expect(described_class.where(name: "2026-12-19_dev_job").exists?).to be(false)
    end

    it "treats a legacy tuple without a runner element as a web-runner definition" do
      ran = []
      definitions = [ [ "2026-12-19_legacy", -> { ran << :block }, nil, false ] ]

      described_class.run_all(definitions: definitions, instance_id: "job-1", logger: quiet_logger, runner_type: :job)
      expect(ran).to be_empty

      described_class.run_all(definitions: definitions, instance_id: "web-1", logger: quiet_logger, runner_type: :web)
      expect(ran).to eq([ :block ])
      expect(described_class.find_by(name: "2026-12-19_legacy").runner_type_web?).to be(true)
    end
  end

  describe ".detected_process_type" do
    it "detects the standalone job process from bin/jobs" do
      expect(described_class.detected_process_type(program_name: "bin/jobs", environment: "production")).to eq(:job)
      expect(described_class.detected_process_type(program_name: "/rails/bin/jobs", environment: "production")).to eq(:job)
    end

    it "detects the web server process" do
      expect(described_class.detected_process_type(program_name: "bin/rails server -b 0.0.0.0", environment: "production")).to eq(:web)
      expect(described_class.detected_process_type(program_name: "/usr/local/bin/puma", environment: "production")).to eq(:web)
    end

    it "returns nil for rake and unknown CLI processes" do
      expect(described_class.detected_process_type(program_name: "/usr/bin/rake", environment: "production")).to be_nil
      expect(described_class.detected_process_type(program_name: "bin/rails runner", environment: "production")).to be_nil
    end

    it "returns nil in the test environment even for a server program name" do
      expect(described_class.detected_process_type(program_name: "bin/jobs", environment: "test")).to be_nil
      expect(described_class.detected_process_type(program_name: "bin/rails server", environment: "test")).to be_nil
    end
  end

  describe ".default_instance_id" do
    it "is globally unique per call and identifies host and process" do
      first = described_class.default_instance_id
      second = described_class.default_instance_id

      expect(first).not_to eq(second)
      expect(first).to include(Socket.gethostname)
      expect(first).to include(Process.pid.to_s)
    end
  end
end
