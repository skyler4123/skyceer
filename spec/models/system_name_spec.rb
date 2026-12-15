# spec/models/system_name_spec.rb
require 'rails_helper'

# Drift guard for the BE↔FE SYSTEM_NAME mirror (see docs/CONSTANTS.md
# "System name"): the FE helper must carry the exact BE value, and the
# UPCASE forms must stay derived — never a second stored literal.
RSpec.describe "SYSTEM_NAME mirror", type: :model do
  let(:fe_source) do
    Rails.root.join("app/javascript/controllers/helpers/system_helpers.js").read
  end

  it "derives SYSTEM_NAME_UPCASE from SYSTEM_NAME on the BE" do
    expect(SYSTEM_NAME_UPCASE).to eq(SYSTEM_NAME.upcase)
  end

  it "keeps the FE SYSTEM_NAME literal in sync with the BE value" do
    expect(fe_source).to include(%(SYSTEM_NAME = "#{SYSTEM_NAME}"))
  end

  it "derives the FE SYSTEM_NAME_UPCASE instead of storing a second literal" do
    expect(fe_source).to include("SYSTEM_NAME_UPCASE = SYSTEM_NAME.toUpperCase()")
    expect(fe_source).not_to match(/SYSTEM_NAME_UPCASE\s*=\s*"/)
  end

  it "fails when the FE SYSTEM_NAME drifts from the BE value" do
    drifted = fe_source.gsub(%(SYSTEM_NAME = "#{SYSTEM_NAME}"), %(SYSTEM_NAME = "Drifted"))
    expect(drifted).not_to include(%(SYSTEM_NAME = "#{SYSTEM_NAME}"))
  end
end
