class FormFieldsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_funnel
  before_action :authorize_funnel_owner!
  before_action :set_funnel_step
  before_action :set_form_field, only: %i[edit update destroy move_up move_down]

  def new
    @form_field = @funnel_step.form_fields.build(position: next_position)
  end

  def create
    @form_field = @funnel_step.form_fields.build(form_field_params)
    @form_field.position ||= next_position
    if @form_field.save
      redirect_to edit_funnel_funnel_step_path(@funnel, @funnel_step), notice: "Field added"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @form_field.update(form_field_params)
      redirect_to edit_funnel_funnel_step_path(@funnel, @funnel_step), notice: "Field updated"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @form_field.destroy
    redirect_to edit_funnel_funnel_step_path(@funnel, @funnel_step), notice: "Field deleted"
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
    @funnel_step = @funnel.funnel_steps.find(params[:funnel_step_id])
  end

  def set_form_field
    @form_field = @funnel_step.form_fields.find(params[:id])
  end

  def authorize_funnel_owner!
    return if current_user.admin? || @funnel.user_id == current_user.id

    redirect_to funnels_path, alert: "Access denied"
  end

  def next_position
    @funnel_step.form_fields.maximum(:position).to_i + 1
  end

  def form_field_params
    params.require(:form_field).permit(
      :label,
      :field_type,
      :required,
      :position,
      :placeholder,
      :help_text,
      :options
    )
  end

  def swap_with_neighbor(direction:)
    neighbor =
      if direction == :up
        @funnel_step.form_fields.where("position < ?", @form_field.position).order(position: :desc).first
      else
        @funnel_step.form_fields.where("position > ?", @form_field.position).order(position: :asc).first
      end

    if neighbor
      @form_field.position, neighbor.position = neighbor.position, @form_field.position
      FormField.transaction do
        @form_field.save!(validate: false)
        neighbor.save!(validate: false)
      end
    end

    redirect_back fallback_location: edit_funnel_funnel_step_path(@funnel, @funnel_step), notice: "Order updated"
  end
end
