require "rails_helper"

# The app locale comes from the language_code cookie on every request. Server
# copy that has no Vietnamese translation (validation messages, helpers) must
# fall back to English instead of rendering "translation missing".
RSpec.describe "App locale fallbacks" do
  it "falls back to English for server-rendered validation messages" do
    messages = I18n.with_locale(:vi) do
      user = User.new
      user.valid?
      user.errors.full_messages
    end

    expect(messages).to include("Email can't be blank")
    expect(messages).to include("Password can't be blank")
    expect(messages.join(" ")).not_to include("translation missing")
  end

  it "falls back to English for server-rendered validation messages in Spanish" do
    messages = I18n.with_locale(:es) do
      user = User.new
      user.valid?
      user.errors.full_messages
    end

    expect(messages).to include("Email can't be blank")
    expect(messages).to include("Password can't be blank")
    expect(messages.join(" ")).not_to include("translation missing")
  end

  it "falls back to English for server-rendered validation messages in French" do
    messages = I18n.with_locale(:fr) do
      user = User.new
      user.valid?
      user.errors.full_messages
    end

    expect(messages).to include("Email can't be blank")
    expect(messages).to include("Password can't be blank")
    expect(messages.join(" ")).not_to include("translation missing")
  end

  it "falls back to English for server-rendered validation messages in Indonesian" do
    messages = I18n.with_locale(:id) do
      user = User.new
      user.valid?
      user.errors.full_messages
    end

    expect(messages).to include("Email can't be blank")
    expect(messages).to include("Password can't be blank")
    expect(messages.join(" ")).not_to include("translation missing")
  end
end
