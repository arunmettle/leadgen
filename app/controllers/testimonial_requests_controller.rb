class TestimonialRequestsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_profile

  def index
    @testimonial_requests = @profile.testimonial_requests.order(created_at: :desc)
  end

  def new
    @testimonial_request = @profile.testimonial_requests.build
  end

  def create
    @testimonial_request = @profile.testimonial_requests.build(testimonial_request_params)
    if @testimonial_request.save
      redirect_to profile_testimonial_requests_path, notice: "Testimonial request created. Share the link below."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_profile
    @profile = current_user.profile
  end

  def testimonial_request_params
    params.require(:testimonial_request).permit(:client_name, :client_email)
  end
end
