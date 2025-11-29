class ProfilesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_profile

  def show
    redirect_to edit_profile_path and return unless @profile.persisted?
  end

  def edit; end

  def update
    if @profile.update(profile_params)
      redirect_to profile_path, notice: "Profile updated"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_profile
    @profile = current_user.profile || current_user.build_profile
  end

  def profile_params
    params.require(:profile).permit(
      :display_name,
      :tagline,
      :bio,
      :phone_number,
      :email,
      :website_url,
      :office_address,
      :license_number,
      :service_areas,
      :facebook_url,
      :instagram_url,
      :linkedin_url,
      :is_public,
      :profile_photo,
      :slug,
      :primary_funnel_id,
      :primary_cta_text
    )
  end
end
