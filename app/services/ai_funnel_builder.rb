# frozen_string_literal: true

class AiFunnelBuilder
  Response = Struct.new(:title, :description, :questions, keyword_init: true)

  def self.build_from_prompt(user:, prompt:)
    raw = fake_ai_response(prompt: prompt, user: user)
    parsed = JSON.parse(raw, symbolize_names: true)

    Response.new(
      title: parsed[:funnel_title],
      description: parsed[:funnel_description],
      questions: parsed.fetch(:questions, []).map do |q|
        {
          body: q[:body],
          field_type: q[:field_type] || "text"
        }
      end
    )
  rescue JSON::ParserError
    Response.new(title: nil, description: nil, questions: [])
  end

  # TODO: Replace with real AI client call (e.g., OpenAI) and handle errors/timeouts.
  def self.fake_ai_response(prompt:, user:)
    {
      funnel_title: "Lead Capture for #{user.profile&.display_name || user.email}",
      funnel_description: "Auto-generated funnel based on your prompt: #{prompt}",
      questions: [
        { body: "What are you looking for?", field_type: "text" },
        { body: "What is your budget?", field_type: "number" },
        { body: "When do you plan to move?", field_type: "text" }
      ]
    }.to_json
  end
end
