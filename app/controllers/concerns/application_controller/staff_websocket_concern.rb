# app/controllers/concerns/application_controller/staff_websocket_concern.rb
#
# WebSocket connection channels for platform staff pages (web admin + mobile
# admin). Staff have no current_company, so the generic WebsocketConcern (which
# requires one) cannot mint their token. This concern authorizes the user
# channel always and, on a ticket detail page, the ticket's company channel so
# the open detail can receive company_ticket_commented/status_changed events.
#
# Ticket controllers override staff_ticket_company_id for their show action.
# Docs: docs/MOBILE.md §8, docs/superpowers/plans/2026-11-26-company-ticket-visibility.md
module ApplicationController::StaffWebsocketConcern
  extend ActiveSupport::Concern

  def set_websocket_channels
    return unless is_signed_in? && current_user

    @channels = [ WEBSOCKET.channel_name(:user, current_user.id) ]
    company_id = staff_ticket_company_id
    @channels << WEBSOCKET.channel_name(:company, company_id) if company_id
    @channels.compact!
  end

  private

  # Ticket detail controllers override this so the company channel is authorized.
  def staff_ticket_company_id
    nil
  end
end
