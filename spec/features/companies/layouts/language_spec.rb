# frozen_string_literal: true

require "rails_helper"

# The language menu markup is shared by the desktop and mobile headers through
# languageOptionsHTML(). This covers the desktop header after that extraction.
RSpec.feature "Header language switch", type: :feature, js: true do
  let(:company) { create(:company) }
  let(:user) { company.user }

  before do
    sign_in(user)
  end

  after do
    begin
      page.execute_script("localStorage.setItem('languageCode', 'en')")
    rescue StandardError
      # The browser may already be closed when a scenario fails early.
    end
  end

  scenario "lists Vietnamese last in the shared language menu" do
    visit company_dashboards_path(company)

    find("[data-language-switch]", wait: 10).click

    codes = page.all("[data-language-code-param]", wait: 10).map { |el| el["data-language-code-param"] }
    expect(codes).to eq(%w[en es fr id vi])
  end

  scenario "switches the signed-in app to Vietnamese from the shared menu" do
    visit company_dashboards_path(company)

    find("[data-language-switch]", wait: 10).click
    find("[data-language-code-param='vi']", wait: 10).click

    expect(page).to have_content("Sức khỏe công ty", wait: 10)
    expect(page.evaluate_script("localStorage.getItem('languageCode')")).to eq("vi")
    expect(find("[data-language-switch]").text.strip).to eq("VI")
  end

  scenario "switches the signed-in app to Spanish from the shared menu" do
    visit company_dashboards_path(company)

    find("[data-language-switch]", wait: 10).click
    find("[data-language-code-param='es']", wait: 10).click

    expect(page).to have_content("Salud de la empresa", wait: 10)
    expect(page.evaluate_script("localStorage.getItem('languageCode')")).to eq("es")
    expect(find("[data-language-switch]").text.strip).to eq("ES")
  end

  scenario "switches the signed-in app to French from the shared menu" do
    visit company_dashboards_path(company)

    find("[data-language-switch]", wait: 10).click
    find("[data-language-code-param='fr']", wait: 10).click

    expect(page).to have_content("Santé des entreprises", wait: 10)
    expect(page.evaluate_script("localStorage.getItem('languageCode')")).to eq("fr")
    expect(find("[data-language-switch]").text.strip).to eq("FR")
  end

  scenario "switches the signed-in app to Indonesian from the shared menu" do
    visit company_dashboards_path(company)

    find("[data-language-switch]", wait: 10).click
    find("[data-language-code-param='id']", wait: 10).click

    expect(page).to have_content("Kesehatan perusahaan", wait: 10)
    expect(page.evaluate_script("localStorage.getItem('languageCode')")).to eq("id")
    expect(find("[data-language-switch]").text.strip).to eq("ID")
  end
end
