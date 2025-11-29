class FunnelStepsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_funnel
  before_action :authorize_funnel_owner!
  before_action :set_funnel_step, only: %i[edit update destroy move_up move_down]

  def index
    @funnel_steps = @funnel.funnel_steps
  end

  def new
    @funnel_step = @funnel.funnel_steps.build(position: @funnel.funnel_steps.maximum(:position).to_i + 1)
  end

  def create
    @funnel_step = @funnel.funnel_steps.build(funnel_step_params)
    @funnel_step.position = @funnel.funnel_steps.maximum(:position).to_i + 1

    if @funnel_step.save
      redirect_to funnel_funnel_steps_path(@funnel), notice: "Step created"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @funnel_step.update(funnel_step_params)
      redirect_to funnel_funnel_steps_path(@funnel), notice: "Step updated"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @funnel_step.destroy
    redirect_to funnel_funnel_steps_path(@funnel), notice: "Step deleted"
  end

  def move_up
    swap_with_neighbor(direction: :up)
  end

  def move_down
    swap_with_neighbor(direction: :down)
  end

  private

  def set_funnel
    @funnel = Funnel.find(params[:funnel_id])
  end

  def set_funnel_step
    @funnel_step = @funnel.funnel_steps.find(params[:id])
  end

  def authorize_funnel_owner!
    return if current_user.admin? || @funnel.user_id == current_user.id

    redirect_to funnels_path, alert: "Access denied"
  end

  def swap_with_neighbor(direction:)
    neighbor =
      if direction == :up
        @funnel.funnel_steps.where("position < ?", @funnel_step.position).order(position: :desc).first
      else
        @funnel.funnel_steps.where("position > ?", @funnel_step.position).order(position: :asc).first
      end

    if neighbor
      @funnel_step.position, neighbor.position = neighbor.position, @funnel_step.position
      FunnelStep.transaction do
        @funnel_step.save!(validate: false)
        neighbor.save!(validate: false)
      end
    end

    redirect_back fallback_location: funnel_funnel_steps_path(@funnel), notice: "Order updated"
  end

  def funnel_step_params
    params.require(:funnel_step).permit(:title, :description)
  end
end
