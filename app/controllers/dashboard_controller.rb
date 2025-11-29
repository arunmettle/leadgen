class DashboardController < ApplicationController
  layout "admin"
  before_action :authenticate_user!
  before_action :authorize_admin!

  def show; end

  private

  def authorize_admin!
    redirect_to(root_path, alert: "Access denied") unless current_user&.admin?
  end
end
