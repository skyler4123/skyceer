# frozen_string_literal: true

class Companies::ChatsPolicy < ApplicationPolicy
  # Informational assistant: every employee with a company record may read it.
  def show? = true

  # The session token is scoped to this employee and company by the controller.
  def create_session? = true
end
