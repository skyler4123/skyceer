require "rails_helper"

RSpec.describe "Homepage locale completeness" do
  def leaf_keys(node, prefix = nil)
    node.flat_map do |key, value|
      path = [ prefix, key ].compact.join(".")
      value.is_a?(Hash) ? leaf_keys(value, path) : path
    end
  end

  it "keeps the locale allowlists in sync" do
    # Order is pinned, not just membership: Vietnamese is intentionally last
    # (added after es/fr/id), and the switcher derives its order from this list.
    expect(PUBLISHED_LOCALES).to eq(%i[en es fr id vi])
    expect(I18n.available_locales).to eq(PUBLISHED_LOCALES)
    expect(LANGUAGE_NAMES.keys).to eq(PUBLISHED_LOCALES)
    expect(OG_LOCALES.keys).to eq(PUBLISHED_LOCALES)
  end

  it "has the same homepage keys in every published locale" do
    english = I18n.t("home", locale: :en)

    (PUBLISHED_LOCALES - [ :en ]).each do |locale|
      localized = I18n.t("home", locale: locale)

      expect(leaf_keys(localized)).to match_array(leaf_keys(english))
    end
  end

  it "has a non-blank value for every homepage key in every published locale" do
    PUBLISHED_LOCALES.each do |locale|
      localized = I18n.t("home", locale: locale)

      leaf_keys(localized).each do |key|
        value = key.split(".").reduce(localized) { |node, segment| node.fetch(segment.to_sym) }

        expect(value.to_s.strip).not_to be_empty, "expected home.#{key} to be present for #{locale}"
      end
    end
  end
end
