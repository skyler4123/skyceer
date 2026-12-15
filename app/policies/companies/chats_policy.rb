# frozen_string_literal: true

class Companies::ChatsPolicy < ApplicationPolicy
  # Informational assistant page: every employee with a company record may use
  # it. The assistant has no access to company data, so there is nothing to
  # scope by permission. See docs/AI_CHAT.md.
  def show? = true

  def token? = true

  # Internal question log: the employee may submit their own question. The
  # log itself is read only by platform staff (Admin::AiChatMessagesController).
  def record_message? = true
end
