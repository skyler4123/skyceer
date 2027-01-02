require "rails_helper"

RSpec.describe "Homepage locales and SEO", type: :request do
  def alternate_links(body)
    Nokogiri::HTML(body).css('link[rel="alternate"][hreflang]').to_h do |link|
      [ link["hreflang"], link["href"] ]
    end
  end

  describe "GET /" do
    it "renders English with self-canonical and reciprocal hreflang" do
      get "/"

      expect(response).to have_http_status(:ok)
      document = Nokogiri::HTML(response.body)

      expect(document.at_css("html")["lang"]).to eq("en")
      expect(response.headers["Content-Language"]).to eq("en")
      expect(document.at_css('link[rel="canonical"]')["href"]).to eq("https://skyceer.com/")
      expect(alternate_links(response.body)).to eq(
        "en" => "https://skyceer.com/",
        "es" => "https://skyceer.com/es",
        "fr" => "https://skyceer.com/fr",
        "id" => "https://skyceer.com/id",
        "vi" => "https://skyceer.com/vi",
        "x-default" => "https://skyceer.com/"
      )
      expect(document.css('link[rel="alternate"][hreflang]').map { |link| link["hreflang"] }).to eq(%w[en es fr id vi x-default])
      expect(response.body).to include("Run Any Business.")

      json_ld = JSON.parse(document.at_css('script[type="application/ld+json"]').text)
      types = json_ld.fetch("@graph").map { |node| node.fetch("@type") }
      expect(types).to include("Organization", "WebSite", "SoftwareApplication")
    end

    it "keeps the existing private browser cache contract" do
      get "/"

      expect(response.headers["Cache-Control"]).to include("private")
      expect(response.headers["Cache-Control"]).to include("max-age=3600")
      expect(response.headers["Cache-Control"]).not_to include("public")
      expect(response.headers["Vary"]).to include("Cookie")
    end

    it "ignores the language cookie so the URL stays authoritative" do
      cookies[:language_code] = "vi"

      get "/"

      document = Nokogiri::HTML(response.body)
      expect(document.at_css("html")["lang"]).to eq("en")
      expect(response.headers["Content-Language"]).to eq("en")
      expect(response.body).to include("Run Any Business.")
    end
  end

  describe "GET /vi" do
    it "renders Vietnamese with self-canonical and reciprocal hreflang" do
      get "/vi"

      expect(response).to have_http_status(:ok)
      document = Nokogiri::HTML(response.body)

      expect(document.at_css("html")["lang"]).to eq("vi")
      expect(response.headers["Content-Language"]).to eq("vi")
      expect(document.at_css('link[rel="canonical"]')["href"]).to eq("https://skyceer.com/vi")
      expect(alternate_links(response.body)).to eq(
        "en" => "https://skyceer.com/",
        "es" => "https://skyceer.com/es",
        "fr" => "https://skyceer.com/fr",
        "id" => "https://skyceer.com/id",
        "vi" => "https://skyceer.com/vi",
        "x-default" => "https://skyceer.com/"
      )
      expect(response.body).to include("Vận hành mọi doanh nghiệp.")
      expect(response.body).not_to include("Run Any Business.")
    end

    it "keeps the existing private browser cache contract" do
      get "/vi"

      expect(response.headers["Cache-Control"]).to include("private")
      expect(response.headers["Cache-Control"]).to include("max-age=3600")
      expect(response.headers["Cache-Control"]).not_to include("public")
      expect(response.headers["Vary"]).to include("Cookie")
    end
  end

  describe "GET /es" do
    it "renders Spanish with self-canonical and reciprocal hreflang" do
      get "/es"

      expect(response).to have_http_status(:ok)
      document = Nokogiri::HTML(response.body)

      expect(document.at_css("html")["lang"]).to eq("es")
      expect(response.headers["Content-Language"]).to eq("es")
      expect(document.at_css('link[rel="canonical"]')["href"]).to eq("https://skyceer.com/es")
      expect(alternate_links(response.body)).to eq(
        "en" => "https://skyceer.com/",
        "es" => "https://skyceer.com/es",
        "fr" => "https://skyceer.com/fr",
        "id" => "https://skyceer.com/id",
        "vi" => "https://skyceer.com/vi",
        "x-default" => "https://skyceer.com/"
      )
      expect(response.body).to include("Dirige cualquier negocio.")
      expect(response.body).not_to include("Run Any Business.")
    end

    it "keeps the existing private browser cache contract" do
      get "/es"

      expect(response.headers["Cache-Control"]).to include("private")
      expect(response.headers["Cache-Control"]).to include("max-age=3600")
      expect(response.headers["Cache-Control"]).not_to include("public")
      expect(response.headers["Vary"]).to include("Cookie")
    end
  end

  describe "GET /fr" do
    it "renders French with self-canonical and reciprocal hreflang" do
      get "/fr"

      expect(response).to have_http_status(:ok)
      document = Nokogiri::HTML(response.body)

      expect(document.at_css("html")["lang"]).to eq("fr")
      expect(response.headers["Content-Language"]).to eq("fr")
      expect(document.at_css('link[rel="canonical"]')["href"]).to eq("https://skyceer.com/fr")
      expect(alternate_links(response.body)).to eq(
        "en" => "https://skyceer.com/",
        "es" => "https://skyceer.com/es",
        "fr" => "https://skyceer.com/fr",
        "id" => "https://skyceer.com/id",
        "vi" => "https://skyceer.com/vi",
        "x-default" => "https://skyceer.com/"
      )
      expect(document.text).to include("Gérez n'importe quelle entreprise.")
      expect(response.body).not_to include("Run Any Business.")
    end

    it "keeps the existing private browser cache contract" do
      get "/fr"

      expect(response.headers["Cache-Control"]).to include("private")
      expect(response.headers["Cache-Control"]).to include("max-age=3600")
      expect(response.headers["Cache-Control"]).not_to include("public")
      expect(response.headers["Vary"]).to include("Cookie")
    end
  end

  describe "GET /id" do
    it "renders Indonesian with self-canonical and reciprocal hreflang" do
      get "/id"

      expect(response).to have_http_status(:ok)
      document = Nokogiri::HTML(response.body)

      expect(document.at_css("html")["lang"]).to eq("id")
      expect(response.headers["Content-Language"]).to eq("id")
      expect(document.at_css('link[rel="canonical"]')["href"]).to eq("https://skyceer.com/id")
      expect(alternate_links(response.body)).to eq(
        "en" => "https://skyceer.com/",
        "es" => "https://skyceer.com/es",
        "fr" => "https://skyceer.com/fr",
        "id" => "https://skyceer.com/id",
        "vi" => "https://skyceer.com/vi",
        "x-default" => "https://skyceer.com/"
      )
      expect(document.text).to include("Kelola Bisnis Apa Pun.")
      expect(response.body).not_to include("Run Any Business.")
    end

    it "keeps the existing private browser cache contract" do
      get "/id"

      expect(response.headers["Cache-Control"]).to include("private")
      expect(response.headers["Cache-Control"]).to include("max-age=3600")
      expect(response.headers["Cache-Control"]).not_to include("public")
      expect(response.headers["Vary"]).to include("Cookie")
    end
  end

  describe "URL normalization" do
    it "redirects /en to the default locale root" do
      get "/en"

      expect(response).to have_http_status(:moved_permanently)
      expect(response.location).to end_with("/")
    end

    it "redirects /en/ to the default locale root" do
      get "/en/"

      expect(response).to have_http_status(:moved_permanently)
      expect(response.location).to end_with("/")
    end

    it "redirects /vi/ to the canonical locale path" do
      get "/vi/"

      expect(response).to have_http_status(:moved_permanently)
      expect(response.location).to end_with("/vi")
    end

    it "redirects /es/ to the canonical locale path" do
      get "/es/"

      expect(response).to have_http_status(:moved_permanently)
      expect(response.location).to end_with("/es")
    end

    it "redirects /fr/ to the canonical locale path" do
      get "/fr/"

      expect(response).to have_http_status(:moved_permanently)
      expect(response.location).to end_with("/fr")
    end

    it "redirects /id/ to the canonical locale path" do
      get "/id/"

      expect(response).to have_http_status(:moved_permanently)
      expect(response.location).to end_with("/id")
    end

    it "returns 404 for an unpublished locale" do
      get "/xx"

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "GET /sitemap.xml" do
    it "lists only the published locale homepages with matching alternates" do
      get "/sitemap.xml"

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("application/xml")
      expect(response.body).to include("<loc>https://skyceer.com/</loc>")
      expect(response.body).to include("<loc>https://skyceer.com/vi</loc>")
      expect(response.body).to include("<loc>https://skyceer.com/es</loc>")
      expect(response.body).to include("<loc>https://skyceer.com/fr</loc>")
      expect(response.body).to include("<loc>https://skyceer.com/id</loc>")
      expect(response.body).to include('hreflang="en"')
      expect(response.body).to include('hreflang="vi"')
      expect(response.body).to include('hreflang="es"')
      expect(response.body).to include('hreflang="fr"')
      expect(response.body).to include('hreflang="id"')
      expect(response.body).to include('hreflang="x-default"')
      expect(response.body.scan(%r{<loc>([^<]+)</loc>}).map(&:first)).to eq([
        "https://skyceer.com/",
        "https://skyceer.com/es",
        "https://skyceer.com/fr",
        "https://skyceer.com/id",
        "https://skyceer.com/vi"
      ])
      expect(response.body).not_to include("/xx")
    end
  end

  describe "GET /robots.txt" do
    it "points crawlers at the sitemap" do
      get "/robots.txt"

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("text/plain")
      expect(response.body).to include("Sitemap: https://skyceer.com/sitemap.xml")
      expect(response.body).not_to include("Disallow: /vi")
      expect(response.body).not_to include("Disallow: /es")
      expect(response.body).not_to include("Disallow: /fr")
      expect(response.body).not_to include("Disallow: /id")
    end
  end
end
