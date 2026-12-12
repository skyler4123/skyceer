# frozen_string_literal: true

require "rails_helper"

# Regression guard for lazy JS loading: the importmap still maps every
# module, but only the entrypoint core is modulepreloaded on a page.
# Page controllers, helpers, and heavy vendor libraries must load on
# demand (Stimulus lazy registration / dynamic import), not upfront.
RSpec.feature "JavaScript lazy loading", type: :feature, js: true do
  def modulepreload_hrefs
    Nokogiri::HTML(page.html).css('link[rel="modulepreload"]').map { |link| link["href"].to_s }
  end

  it "preloads only the entrypoint core, not heavy page-specific modules" do
    visit root_path

    hrefs = modulepreload_hrefs

    # Success case: the core entrypoint is still preloaded.
    expect(hrefs.any? { |href| href.include?("/application-") }).to be(true)

    # Failure cases: page-specific and heavy modules are not preloaded.
    expect(hrefs.any? { |href| href.include?("apexcharts-") }).to be(false)
    expect(hrefs.any? { |href| href.include?("deep-chat-") }).to be(false)
    expect(hrefs.any? { |href| href.include?("sweetalert2-") }).to be(false)
    expect(hrefs.any? { |href| href.include?("qrcode-") }).to be(false)
    expect(hrefs.any? { |href| href.include?("employees/index_controller-") }).to be(false)
    expect(hrefs.size).to be < 20
  end

  it "still boots the homepage Stimulus controller" do
    visit root_path

    expect(page).to have_selector('[role="sign-in-button"]', text: "Sign In")
  end
end
