# frozen_string_literal: true

class Lead < ApplicationRecord
  belongs_to :funnel
  has_many :lead_answers, dependent: :destroy

  validates :email, presence: true

  def apply_ai_score!
    result = AiLeadScorer.score(lead: self)
    update(score: result.score, summary: result.summary)
  end
end
