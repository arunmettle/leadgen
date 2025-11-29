# frozen_string_literal: true

class AiLeadScorer
  Response = Struct.new(:score, :summary, keyword_init: true)

  def self.score(lead:)
    score = base_score(lead)
    summary = build_summary(lead, score)
    Response.new(score: score.clamp(0, 100), summary: summary)
  end

  def self.base_score(lead)
    s = 50
    s += 10 if lead.email.present?
    s += 10 if lead.phone.present?

    lead.lead_answers.each do |answer|
      value = answer.value.to_s.downcase
      s += 10 if value.include?("soon") || value.include?("ready")
      s += 10 if value.match?(/(1|2|3)\s*(week|month)/)
      s -= 10 if value.include?("just looking")
    end

    s
  end

  def self.build_summary(lead, score)
    timeline = lead.lead_answers.find { |a| a.value.to_s.downcase.include?("month") || a.value.to_s.downcase.include?("week") }&.value
    key_request = lead.lead_answers.first&.value

    parts = []
    parts << (score > 70 ? "Highly engaged lead" : "Lead captured")
    parts << "Timeline: #{timeline}" if timeline.present?
    parts << "Request: #{key_request}" if key_request.present?
    parts.compact.join(". ")
  end
end
