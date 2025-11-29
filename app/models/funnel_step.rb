# frozen_string_literal: true

class FunnelStep < ApplicationRecord
  belongs_to :funnel
  has_many :form_fields, -> { order(:position) }, dependent: :destroy

  default_scope { order(:position) }
end
