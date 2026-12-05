class Admin::ApplicationController < ApplicationController
  layout "admin"

  include ApplicationController::StaffWebsocketConcern

  before_action :only_admin_can_access
  before_action :set_websocket_channels

  private

  # def set_retail
  #   retail_id = params[:retail_id]
  #   @retail = Company.find(retail_id) if retail_id.present?
  # end
  def only_admin_can_access
    redirect_to root_path unless current_user&.platform_staff?
  end
end
