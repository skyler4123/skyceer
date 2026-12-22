# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Registrations referral stash cookie", type: :request do
  it "sets the referral_code cookie when ref is present" do
    get sign_up_path(ref: "REF-ABC12345")

    expect(cookies[:referral_code]).to eq("REF-ABC12345")
  end

  it "clears the referral_code cookie when ref is absent" do
    get sign_up_path(ref: "REF-ABC12345")
    expect(cookies[:referral_code]).to eq("REF-ABC12345")

    get sign_up_path
    expect(cookies[:referral_code]).to be_blank
  end
end
