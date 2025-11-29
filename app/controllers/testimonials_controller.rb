class TestimonialsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_profile
  before_action :set_testimonial, only: %i[edit update destroy publish]

  def index
    @testimonials = @profile.testimonials.order(created_at: :desc)
  end

  def review
    @testimonials = @profile.testimonials.where(status: "pending").order(created_at: :desc)
  end

  def new
    @testimonial = @profile.testimonials.build
  end

  def create
    @testimonial = @profile.testimonials.build(testimonial_params)
    if @testimonial.save
      redirect_to profile_testimonials_path, notice: "Testimonial created"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @testimonial.update(testimonial_params)
      redirect_to profile_testimonials_path, notice: "Testimonial updated"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @testimonial.destroy
    redirect_to profile_testimonials_path, notice: "Testimonial deleted"
  end

  def publish
    if @testimonial.update(status: "published")
      redirect_back fallback_location: profile_testimonials_path, notice: "Testimonial published"
    else
      redirect_back fallback_location: profile_testimonials_path, alert: "Could not publish testimonial"
    end
  end

  private

  def set_profile
    @profile = current_user.profile
  end

  def set_testimonial
    @testimonial = @profile.testimonials.find(params[:id])
  end

  def testimonial_params
    params.require(:testimonial).permit(:client_name, :body, :rating, :status, :position)
  end
end
