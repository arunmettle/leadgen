class Public::TestimonialsController < ApplicationController
  skip_before_action :authenticate_user!, raise: false
  before_action :load_request

  def new
    @testimonial = @testimonial_request.testimonial || @testimonial_request.build_testimonial(
      client_name: @testimonial_request.client_name.presence,
      rating: 5
    )
  end

  def create
    @testimonial = @testimonial_request.build_testimonial(testimonial_params.merge(profile: @profile, status: "pending"))
    if @testimonial.save
      @testimonial_request.update(status: "responded", responded_at: Time.current)
      redirect_to root_path, notice: "Thanks for your feedback!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def load_request
    @testimonial_request = TestimonialRequest.find_by(token: params[:token], status: "open")
    unless @testimonial_request
      render :expired, status: :gone
      return
    end
    @profile = @testimonial_request.profile
  end

  def testimonial_params
    params.fetch(:testimonial, {}).permit(:client_name, :rating, :body)
  end
end
