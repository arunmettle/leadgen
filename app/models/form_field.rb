# frozen_string_literal: true

class FormField < ApplicationRecord
  belongs_to :funnel_step

  validates :label, presence: true
  validates :field_type, presence: true

  def required?
    !!self[:required]
  end
end
