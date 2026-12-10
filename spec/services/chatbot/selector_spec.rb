# frozen_string_literal: true

require "rails_helper"

RSpec.describe Chatbot::Selector do
  let(:service) { instance_double(Ai::GeminiService) }
  let(:messages) { [ { role: "user", content: "Where do I manage roles?" } ] }

  before do
    Chatbot::Corpus.reset!
    Chatbot::Catalog.reset!
    allow(Ai::GeminiService).to receive(:new).and_return(service)
    allow(Chatbot::Catalog).to receive(:prompt_text).and_return(
      "[page] authorization-roles | Roles | Authorization > Roles\nuse: Manage roles."
    )
  end

  def respond_with(text)
    allow(service).to receive(:call).and_return({ text: text })
  end

  it "returns known catalog ids from strict JSON" do
    expect(Ai::GeminiService).to receive(:new)
      .with(read_timeout: described_class::TIMEOUT_SECONDS, open_timeout: described_class::TIMEOUT_SECONDS)
      .and_return(service)
    respond_with('{"ids":["authorization-roles","not-a-real-page"]}')

    expect(described_class.call(messages: messages)).to eq([ "authorization-roles" ])
  end

  it "accepts ids wrapped in a markdown fence" do
    respond_with("```json\n{\"ids\":[\"authorization-roles\"]}\n```")

    expect(described_class.call(messages: messages)).to eq([ "authorization-roles" ])
  end

  it "accepts pages or entries as the key" do
    respond_with('{"pages":["authorization-roles"]}')

    expect(described_class.call(messages: messages)).to eq([ "authorization-roles" ])
  end

  it "caps the selection at five entries" do
    ids = Chatbot::Catalog.entries.first(6).map(&:id)
    respond_with({ ids: ids }.to_json)

    expect(described_class.call(messages: messages).size).to eq(described_class::MAX_SELECTED)
  end

  it "does not call the provider without a user message" do
    expect(service).not_to receive(:call)

    expect(described_class.call(messages: [ { role: "assistant", content: "Hello" } ])).to eq([])
  end

  it "falls back to an empty selection when the provider fails" do
    allow(service).to receive(:call)
      .and_raise(Ai::Error.new("boom", provider: :gemini, code: :request_failed))

    expect(described_class.call(messages: messages)).to eq([])
  end

  it "falls back to an empty selection when the answer is not JSON" do
    respond_with("I think the Roles page is best.")

    expect(described_class.call(messages: messages)).to eq([])
  end

  it "includes recent turns so a follow-up keeps its subject" do
    conversation = [
      { role: "user", content: "Where do I manage roles?" },
      { role: "assistant", content: "Open Authorization → Roles." },
      { role: "user", content: "And how do I add one?" }
    ]
    respond_with('{"ids":["authorization-roles"]}')

    expect(service).to receive(:call) do |messages:, **|
      prompt = messages.first[:content]
      expect(prompt).to include("Where do I manage roles?")
      expect(prompt).to include("And how do I add one?")
      expect(prompt).to include("If the user writes in Vietnamese")
      expect(prompt).to include("ui-labels")
      { text: '{"ids":["authorization-roles"]}' }
    end

    described_class.call(messages: conversation)
  end
end
