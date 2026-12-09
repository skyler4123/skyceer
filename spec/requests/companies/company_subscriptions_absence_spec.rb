# frozen_string_literal: true

require "rails_helper"

# This feature is backend-only until the self-serve payment surface ships.
# These guards fail loudly if someone adds a purchase route or controller
# without the rest of the rollout.
RSpec.describe "Company subscription purchase surface", type: :request do
  let(:company) { create(:company, :without_signup_promo) }

  it "does not expose a subscriptions route" do
    get "/companies/#{company.id}/subscriptions"

    expect(response).to have_http_status(:not_found)
  end

  it "does not expose a company_subscriptions route" do
    get "/companies/#{company.id}/company_subscriptions"

    expect(response).to have_http_status(:not_found)
  end

  it "does not expose a plans route" do
    get "/companies/#{company.id}/plans"

    expect(response).to have_http_status(:not_found)
  end
end
