# frozen_string_literal: true

class Funnel < ApplicationRecord
  belongs_to :user
  has_many :leads, dependent: :destroy
  has_many :funnel_steps, -> { order(:position) }, dependent: :destroy

  validates :title, presence: true
  validates :public_slug, presence: true, uniqueness: true

  before_validation :ensure_public_slug

  private

  def ensure_public_slug
    return if public_slug.present?

    base = (title.presence || "funnel").parameterize
    candidate = base
    suffix = 1
    while Funnel.exists?(public_slug: candidate)
      suffix += 1
      candidate = "#{base}-#{suffix}"
    end
    self.public_slug = candidate
  end
end
