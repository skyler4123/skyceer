require "rails_helper"

RSpec.feature "Homepage locales", type: :feature do
  it "switches from English to Vietnamese and back with crawlable links" do
    visit root_path

    expect(page.find("html")["lang"]).to eq("en")
    expect(page).to have_content("Run Any Business.")

    click_link "Tiếng Việt", match: :first

    expect(page).to have_current_path("/vi")
    expect(page.find("html")["lang"]).to eq("vi")
    expect(page).to have_content("Vận hành mọi doanh nghiệp.")
    expect(page).not_to have_content("Run Any Business.")

    click_link "English", match: :first

    expect(page).to have_current_path("/")
    expect(page.find("html")["lang"]).to eq("en")
    expect(page).to have_content("Run Any Business.")
  end

  it "switches from English to Spanish and back with crawlable links" do
    visit root_path

    click_link "Español", match: :first

    expect(page).to have_current_path("/es")
    expect(page.find("html")["lang"]).to eq("es")
    expect(page).to have_content("Dirige cualquier negocio.")
    expect(page).not_to have_content("Run Any Business.")

    click_link "English", match: :first

    expect(page).to have_current_path("/")
    expect(page.find("html")["lang"]).to eq("en")
    expect(page).to have_content("Run Any Business.")
  end

  it "switches from English to French and back with crawlable links" do
    visit root_path

    click_link "Français", match: :first

    expect(page).to have_current_path("/fr")
    expect(page.find("html")["lang"]).to eq("fr")
    expect(page).to have_content("Gérez n'importe quelle entreprise.")
    expect(page).not_to have_content("Run Any Business.")

    click_link "English", match: :first

    expect(page).to have_current_path("/")
    expect(page.find("html")["lang"]).to eq("en")
    expect(page).to have_content("Run Any Business.")
  end

  it "switches from English to Indonesian and back with crawlable links" do
    visit root_path

    click_link "Bahasa Indonesia", match: :first

    expect(page).to have_current_path("/id")
    expect(page.find("html")["lang"]).to eq("id")
    expect(page).to have_content("Kelola Bisnis Apa Pun.")
    expect(page).not_to have_content("Run Any Business.")

    click_link "English", match: :first

    expect(page).to have_current_path("/")
    expect(page.find("html")["lang"]).to eq("en")
    expect(page).to have_content("Run Any Business.")
  end

  it "lists the homepage language switcher with Vietnamese last" do
    visit root_path

    switcher = find("[data-controller='home--language']")
    hrefs = switcher.all("a").map { |link| link["href"].sub(%r{\Ahttps?://[^/]+}, "") }

    expect(hrefs).to eq([ "/", "/es", "/fr", "/id", "/vi" ])
  end

  it "links the logo to the current locale homepage" do
    visit "/vi"

    within("header") do
      first("a", text: SYSTEM_NAME).click
    end

    expect(page).to have_current_path("/vi")
  end

  it "aligns the app language preference and demo labels with the chosen locale", js: true do
    visit root_path

    click_link "Tiếng Việt", match: :first

    expect(page).to have_current_path("/vi")
    expect(page.evaluate_script("localStorage.getItem('languageCode')")).to eq("vi")
    expect(page.evaluate_script("document.cookie")).to include("language_code=vi")
    expect(find('[data-live="sales"]').text).to match(/[\d.,]+\s*\$/)
  end
end
