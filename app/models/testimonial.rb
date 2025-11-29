# frozen_string_literal: true

class Testimonial < ApplicationRecord
  belongs_to :profile
  belongs_to :testimonial_request, optional: true

  validates :client_name, presence: true
  validates :body, presence: true
  validates :rating, presence: true,
                     numericality: { only_integer: true },
                     inclusion: { in: 1..5 }

  default_scope { order(:position) }

  STATUSES = %w[pending published rejected].freeze

  scope :pending, -> { where(status: "pending") }
  scope :published, -> { where(status: "published") }
  scope :rejected, -> { where(status: "rejected") }
end
