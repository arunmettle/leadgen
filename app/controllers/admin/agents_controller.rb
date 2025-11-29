class Admin::AgentsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin
  before_action :set_user, only: %i[show edit update]
  before_action :ensure_profile, only: %i[edit update]

  layout "admin"

  def index
    @agents = User.where(role: %w[agent admin]).includes(:profile).order(:email)
  end

  def show; end

  def edit; end

  def update
    if @user.update(admin_user_params)
      redirect_to admin_agent_path(@user), notice: "Agent updated"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def ensure_profile
    @user.profile || @user.build_profile
  end

  def require_admin
    redirect_to root_path, alert: "Admins only" unless current_user.admin?
  end

  def admin_user_params
    params.require(:user).permit(
      :email,
      :role,
      :active,
      profile_attributes: [
        :id,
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
      ]
    )
  end
end
