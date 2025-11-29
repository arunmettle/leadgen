class FunnelsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_agent_or_admin
  before_action :set_funnel, only: %i[show edit update destroy]
  before_action :authorize_funnel_owner!, only: %i[show edit update destroy]

  def index
    @funnels = current_user.funnels.order(created_at: :desc)
  end

  def new
    @funnel = current_user.funnels.build
  end

  def create
    @funnel = current_user.funnels.build(funnel_params)
    if @funnel.save
      redirect_to funnels_path, notice: "Funnel created"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @total_leads = @funnel.leads.count
    @leads_this_week = @funnel.leads.where("created_at >= ?", 1.week.ago).count
    @average_score = @funnel.leads.where.not(score: nil).average(:score)&.round
    @top_leads = @funnel.leads.where.not(score: nil).order(score: :desc).limit(5)
  end

  def edit; end

  def update
    if @funnel.update(funnel_params)
      redirect_to funnels_path, notice: "Funnel updated"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @funnel.destroy
    redirect_to funnels_path, notice: "Funnel deleted"
  end

  def new_ai; end

  def create_ai
    prompt = params[:prompt].to_s
    ai_result = AiFunnelBuilder.build_from_prompt(user: current_user, prompt: prompt)

    ActiveRecord::Base.transaction do
      funnel = current_user.funnels.create!(
        title: ai_result.title.presence || "AI Funnel",
        description: ai_result.description
      )

      ai_result.questions.each_with_index do |q, idx|
        funnel.questions.create!(
          body: q[:body],
          field_type: q[:field_type],
          position: idx + 1
        )
      end
    end

    redirect_to funnels_path, notice: "AI funnel created. You can now edit it."
  rescue ActiveRecord::RecordInvalid => e
    flash.now[:alert] = "Could not create AI funnel: #{e.message}"
    render :new_ai, status: :unprocessable_entity
  end

  private

  def funnel_params
    params.require(:funnel).permit(
      :title,
      :description
    )
  end

  def require_agent_or_admin
    return if current_user.agent? || current_user.admin?

    redirect_to root_path, alert: "Access denied"
  end

  def set_funnel
    @funnel = Funnel.find(params[:id])
  end

  def authorize_funnel_owner!
    return if current_user.admin? || @funnel.user_id == current_user.id

    redirect_to funnels_path, alert: "You cannot edit this funnel"
  end
end
