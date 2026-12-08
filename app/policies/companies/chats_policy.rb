# frozen_string_literal: true

class Companies::ChatsPolicy < ApplicationPolicy
  # Informational assistant page: every employee with a company record may use
  # it. The assistant has no access to company data, so there is nothing to
  # scope by permission. See docs/AI_CHAT.md.
  def show? = true

  def token? = true
end
