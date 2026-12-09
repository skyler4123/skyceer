require "rails_helper"

RSpec.describe "RedirectController#companies", type: :request do
  let(:user) { create(:user, system_role: :company_owner) }

  before { get sign_in_for_test_path(email: user.email) }

  it "redirects to the company dashboard when the user belongs to a company" do
    company = create(:company, user: user)

    get companies_redirect_index_path

    expect(response).to redirect_to(company_dashboards_path(company))
    expect(flash[:alert]).to be_nil
  end

  it "redirects to the homepage with an alert when the user has no company" do
    get companies_redirect_index_path

    expect(response).to redirect_to(root_path)
    expect(flash[:alert]).to eq("You don't have a company yet. Create your first company to open your dashboard.")
  end

  it "redirects to the Vietnamese homepage with a Vietnamese alert when the language cookie is vi" do
    cookies[:language_code] = "vi"

    get companies_redirect_index_path

    expect(response).to redirect_to(localized_home_path(locale: "vi"))
    expect(flash[:alert]).to eq("Bạn chưa có công ty nào. Hãy tạo công ty đầu tiên để mở bảng điều khiển.")
  end

  it "falls back to English for an unsupported language cookie" do
    cookies[:language_code] = "fr"

    get companies_redirect_index_path

    expect(response).to redirect_to(root_path)
    expect(flash[:alert]).to eq("You don't have a company yet. Create your first company to open your dashboard.")
  end

  describe "when the first-company door is closed" do
    before do
      stub_const("MAX_COMPANY_OWNERS", 0)
      fresh_user = create(:user)
      get sign_in_for_test_path(email: fresh_user.email)
    end

    it "does not tell a fresh account to create a company it cannot create" do
      get companies_redirect_index_path

      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq(I18n.t("redirect.companies.no_company_closed"))
    end
  end
end
