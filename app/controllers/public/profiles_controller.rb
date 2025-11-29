class Public::ProfilesController < ApplicationController
  skip_before_action :authenticate_user!, raise: false

  def show
    @profile = Profile.find_by(slug: params[:slug])
    unless accessible_profile?(@profile)
      redirect_to root_path, alert: "Profile not available"
      return
    end

    @user = @profile.user
    @primary_funnel = @profile.primary_funnel
    @testimonials = @profile.testimonials
  end

  private

  def accessible_profile?(profile)
    return false unless profile&.is_public?
    profile.user.agent? || profile.user.admin?
  end
end
