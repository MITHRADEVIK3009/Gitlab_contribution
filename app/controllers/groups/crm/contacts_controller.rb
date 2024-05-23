# frozen_string_literal: true

class Groups::Crm::ContactsController < Groups::ApplicationController
  feature_category :team_planning
  urgency :low

  before_action :validate_root_group!
  before_action :authorize_read_crm_contact!, only: :index
  before_action :authorize_admin_crm_contact!, except: :index

  def index; end

  def new
    render action: "index"
  end

  def edit
    render action: "index"
  end

  private

  def authorize_admin_crm_contact!
    render_404 unless can?(current_user, :admin_crm_contact, group)
  end

  def authorize_read_crm_contact!
    render_404 unless can?(current_user, :read_crm_contact, group)
  end
end
