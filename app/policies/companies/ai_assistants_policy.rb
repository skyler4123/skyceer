# frozen_string_literal: true

class Companies::AiAssistantsPolicy < ApplicationPolicy
  # Any employee of the company may open and use the assistant.
  def show? = true
  def create? = true
end
