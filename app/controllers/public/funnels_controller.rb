class Public::FunnelsController < ApplicationController
  skip_before_action :authenticate_user!, raise: false
  before_action :set_funnel
  before_action :set_step, only: %i[show_step submit_step]

  def show
    @lead = Lead.new
  end

  def submit
    if preview_mode?
      redirect_to "/f/#{@funnel.public_slug}/thank-you?preview=1"
      return
    end

    @lead = Lead.new(lead_params.merge(funnel: @funnel))

    ActiveRecord::Base.transaction do
      @lead.save!
      answers_params.each do |question_id, value|
        next if value.blank?

        @lead.lead_answers.create!(
          question_id: question_id,
          value: value
        )
      end

      ai_result = AiLeadScorer.score(lead: @lead)
      @lead.update!(score: ai_result.score, summary: ai_result.summary)
    end

    redirect_to "/f/#{@funnel.public_slug}/thank-you"
  rescue ActiveRecord::RecordInvalid
    render :show, status: :unprocessable_entity
  end

  def thank_you; end

  def show_step
    set_step_context
    @stored_values = current_step_values
    @errors = {}
  end

  def submit_step
    set_step_context
    fields_params = params.fetch(:fields, {}).permit!.to_h
    @errors = {}

    if preview_mode?
      store_step_values(fields_params)
      redirect_to(@next_step ? step_path(@next_step.position, preview: 1) : thank_you_path(preview: 1))
      return
    end

    @funnel_step.form_fields.each do |field|
      value = fields_params[field.id.to_s]
      label = field.label.presence || "This field"
      if field.required? && (value.blank? || (value.is_a?(Array) && value.reject(&:blank?).empty?))
        @errors[field.id] = "#{label} is required"
        next
      end

      next if value.blank?

      case field.field_type
      when "email"
        @errors[field.id] = "#{label} must be a valid email" unless value.match?(URI::MailTo::EMAIL_REGEXP)
      when "phone"
        @errors[field.id] = "#{label} must be a valid phone number" unless value.to_s.match?(/\A[\d\+\-\s().]+\z/)
      when "number"
        begin
          Float(value)
        rescue ArgumentError, TypeError
          @errors[field.id] = "#{label} must be a number"
        end
      when "date"
        begin
          Date.parse(value.to_s)
        rescue ArgumentError
          @errors[field.id] = "#{label} must be a valid date"
        end
      when "select", "radio", "checkbox"
        opts = (field.options || "").split(/\r?\n/).reject(&:blank?)
        if opts.any?
          if value.is_a?(Array)
            invalid = value.reject(&:blank?) - opts
            @errors[field.id] = "#{label} has invalid choice" if invalid.any?
          else
            @errors[field.id] = "#{label} has invalid choice" unless opts.include?(value)
          end
        end
      end
    end

    if @errors.any?
      @stored_values = current_step_values.merge(fields_params)
      render :show_step, status: :unprocessable_entity
      return
    end

    store_step_values(fields_params)

    if @next_step
      redirect_to step_path(@next_step.position)
    else
      persist_lead_from_session
      redirect_to thank_you_path
    end
  end

  private

  def set_funnel
    @funnel = Funnel.find_by!(public_slug: params[:slug])
  end

  def set_step
    @funnel_step = @funnel.funnel_steps.find_by!(position: params[:step_position])
  end

  def lead_params
    params.fetch(:lead, {}).permit(:name, :email, :phone)
  end

  def answers_params
    {}
  end

  def current_step_values
    session.dig(:funnel_responses, @funnel.id.to_s, @funnel_step.position.to_s) || {}
  end

  def store_step_values(values)
    session[:funnel_responses] ||= {}
    session[:funnel_responses][@funnel.id.to_s] ||= {}
    session[:funnel_responses][@funnel.id.to_s][@funnel_step.position.to_s] = values
  end

  def set_step_context
    @steps = @funnel.funnel_steps
    @current_step_number = @steps.index(@funnel_step)&.+(1) || @funnel_step.position
    @total_steps = @steps.size
    @progress_percent = ((@current_step_number.to_f / @total_steps) * 100).round

    idx = @steps.find_index(@funnel_step) || 0
    @previous_step = idx.positive? ? @steps[idx - 1] : nil
    @next_step = @steps[idx + 1]
  end

  def preview_mode?
    params[:preview].present?
  end

  def step_path(position, preview: nil)
    url_for(
      controller: "public/funnels",
      action: "show_step",
      slug: @funnel.public_slug,
      step_position: position,
      preview: preview,
      only_path: true
    )
  end

  def thank_you_path(preview: nil)
    url_for(
      controller: "public/funnels",
      action: "thank_you",
      slug: @funnel.public_slug,
      preview: preview,
      only_path: true
    )
  end

  def persist_lead_from_session
    responses = session.dig(:funnel_responses, @funnel.id.to_s) || {}
    flat = responses.values.reduce({}) { |acc, h| acc.merge(h) }

    email_value = find_field_value(flat, type: "email")
    name_value = find_field_value(flat, type: "text", label_match: /name/i)
    phone_value = find_field_value(flat, type: "phone")

    lead = Lead.create!(
      funnel: @funnel,
      email: email_value.presence || "unknown@example.com",
      name: name_value,
      phone: phone_value
    )

    flat.each do |field_id, value|
      lead.lead_answers.create!(
        form_field_id: field_id,
        value: value.is_a?(Array) ? value.reject(&:blank?).join(", ") : value
      )
    end

    session[:funnel_responses].delete(@funnel.id.to_s)
  rescue ActiveRecord::RecordInvalid
    session[:funnel_responses].delete(@funnel.id.to_s)
  end

  def find_field_value(flat_hash, type:, label_match: nil)
    field_ids = @funnel.funnel_steps.flat_map(&:form_fields).select do |ff|
      ff.field_type == type && (label_match.nil? || ff.label.to_s.match?(label_match))
    end
    field_ids.each do |ff|
      val = flat_hash[ff.id.to_s] || flat_hash[ff.id]
      return val if val.present?
    end
    nil
  end
end
