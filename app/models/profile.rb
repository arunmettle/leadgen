# frozen_string_literal: true

class Profile < ApplicationRecord
  belongs_to :user
  belongs_to :primary_funnel, class_name: "Funnel", optional: true
  has_one_attached :profile_photo
  has_many :testimonials, dependent: :destroy
  has_many :testimonial_requests, dependent: :destroy

  validates :display_name, presence: true, length: { maximum: 120 }
  validates :tagline, length: { maximum: 160 }, allow_blank: true
  validates :bio, length: { maximum: 2000 }, allow_blank: true
  validates :phone_number, length: { maximum: 30 }, allow_blank: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :website_url, :facebook_url, :instagram_url, :linkedin_url,
            format: { with: URI::DEFAULT_PARSER.make_regexp(%w[http https]) },
            allow_blank: true
  validates :slug, presence: true, uniqueness: true
  validates :primary_cta_text, presence: true, if: -> { primary_funnel_id.present? }

  before_validation :ensure_slug
  scope :publicly_visible, -> { where(is_public: true) }

  def completeness_percentage
    fields = [
      display_name, tagline, bio, phone_number, email, website_url,
      office_address, license_number, service_areas
    ]
    filled = fields.compact.count(&:present?)
    filled += 1 if profile_photo.attached?
    total = fields.size + 1
    ((filled.to_f / total) * 100).round
  end

  def average_rating
    testimonials.published.average(:rating)&.to_f
  end

  def rating_count
    testimonials.published.count
  end

  private

  def ensure_slug
    return if slug.present?

    base = (display_name.presence || user.email.split("@").first).parameterize
    candidate = base.presence || "profile"
    suffix = 1
    while Profile.exists?(slug: candidate)
      suffix += 1
      candidate = "#{base}-#{suffix}"
    end
    self.slug = candidate
  end
end
