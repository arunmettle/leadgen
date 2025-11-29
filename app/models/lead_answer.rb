# frozen_string_literal: true

class LeadAnswer < ApplicationRecord
  belongs_to :lead
  belongs_to :question, optional: true
  belongs_to :form_field, optional: true
end
