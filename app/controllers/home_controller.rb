class HomeController < ApplicationController
  before_action :authenticate_user!
  before_action :redirect_admin_to_dashboard

  def index
  end

  private

  def redirect_admin_to_dashboard
    redirect_to dashboard_path if current_user&.admin?
  end
end
