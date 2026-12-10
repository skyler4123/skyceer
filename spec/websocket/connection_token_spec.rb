# frozen_string_literal: true

require "rails_helper"

RSpec.describe "WEBSOCKET connection token" do
  def decode(segment)
    JSON.parse(Base64.urlsafe_decode64(segment + "=" * ((4 - (segment.length % 4)) % 4)))
  end

  def claims_for(token)
    decode(token.split(".")[1])
  end

  it "signs an HS256 token carrying the user and channels" do
    token = WEBSOCKET.token(sub: "user-1", channels: [ "company_1", "user-1" ])
    header = decode(token.split(".").first)

    expect(header["alg"]).to eq("HS256")
    expect(claims_for(token)).to include(
      "sub" => "user-1",
      "channels" => [ "company_1", "user-1" ]
    )
  end

  it "does not expire the token" do
    token = WEBSOCKET.token(sub: "user-1", channels: [ "company_1" ])

    expect(claims_for(token)).not_to have_key("exp")
  end

  it "omits channels when none are given" do
    token = WEBSOCKET.token(sub: "user-1", channels: nil)

    expect(claims_for(token)).not_to have_key("channels")
  end
end
