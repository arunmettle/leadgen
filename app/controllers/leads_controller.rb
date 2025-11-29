class LeadsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_agent_or_admin
  before_action :set_leads_scope
  before_action :set_lead, only: :show

  def index
    @leads = @leads_scope.includes(:funnel).order(created_at: :desc)
  end

  def show
    @answers = @lead.lead_answers.includes(:question)
  end

  private

  def set_leads_scope
    if current_user.admin?
      @leads_scope = Lead.all
    else
      @leads_scope = Lead.joins(:funnel).where(funnels: { user_id: current_user.id })
    end
  end

  def set_lead
    @lead = @leads_scope.find(params[:id])
  end

  def require_agent_or_admin
    redirect_to root_path, alert: "Access denied" unless current_user.agent? || current_user.admin?
  end
end
