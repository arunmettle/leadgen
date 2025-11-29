# frozen_string_literal: true

class TestimonialRequest < ApplicationRecord
  belongs_to :profile
  has_one :testimonial, dependent: :nullify

  validates :profile, presence: true
  validates :token, presence: true, uniqueness: true

  STATUSES = %w[open sent completed cancelled].freeze

  before_validation :ensure_token, on: :create

  def public_url
    route_defaults = Rails.application.routes.default_url_options
    mailer_defaults = Rails.application.config.action_mailer.default_url_options || {}
    host = route_defaults[:host] || mailer_defaults[:host] || "localhost:3000"
    protocol = route_defaults[:protocol] || mailer_defaults[:protocol] || "https"

    Rails.application.routes.url_helpers.url_for(
      controller: "public/testimonials",
      action: "new",
      token: token,
      host: host,
      protocol: protocol
    )
  end

  private

  def ensure_token
    return if token.present?

    self.token = generate_unique_token
  end

  def generate_unique_token
    loop do
      candidate = SecureRandom.urlsafe_base64(16)
      break candidate unless TestimonialRequest.exists?(token: candidate)
    end
  end
end
