class AgentsController < ApplicationController
  skip_before_action :authenticate_user!

  def show
    @user = User.find(params[:id])
    @profile = @user.profile

    unless public_profile?(@user, @profile)
      redirect_to root_path, alert: "Profile not available"
      return
    end
  end

  private

  def public_profile?(user, profile)
    return false unless user&.active? && profile&.is_public?
    user.agent? || user.admin?
  end
end
