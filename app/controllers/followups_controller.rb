require 'csv'

class FollowupsController < ApplicationController
  layout 'admin'
  self.main_menu = false

  helper :sort
  include SortHelper

  accept_api_auth :index, :show, :create, :update, :destroy

  before_action :authorize_global
  before_action :find_followup, only: [:show, :edit, :update, :destroy]
  before_action -> { check_permission(:view_followups) }, only: [:index, :show]
  before_action -> { check_permission(:manage_followups) }, only: [:new, :create, :edit, :update, :destroy]

  def index
    scope = Followup.sorted.like(params[:call_customer]).to_a
    @followup_count = scope.size

    respond_to do |format|
      format.html do
        @limit = per_page_option
        @pages = Paginator.new @followup_count, @limit, params[:page]
        @followups = scope.slice(@pages.offset, @pages.per_page) || []
      end
      format.api do
        @offset, @limit = api_offset_and_limit
        @followups = scope.slice(@offset, @limit) || []
      end
      format.csv do
        send_data followups_to_csv(scope),
                  type: 'text/csv; header=present',
                  filename: 'followups.csv'
      end
    end
  end

  def show
    respond_to do |format|
      format.html
      format.api
    end
  end

  def new
    @followup = Followup.new
    respond_to do |format|
      format.html
      format.js
    end
  end

  def create
    @followup = Followup.new
    @followup.safe_attributes = params[:followup] || {}
    @followup.creator = User.current

    if @followup.save
      flash[:notice] = l(:notice_successful_create)
      respond_to do |format|
        format.html { redirect_to followups_path }
        format.js
        format.api { render action: 'show', status: :created, location: followup_url(@followup) }
      end
    else
      respond_to do |format|
        format.html { render action: 'new' }
        format.js { render action: 'new' }
        format.api { render_validation_errors(@followup) }
      end
    end
  end

  def edit
    respond_to do |format|
      format.html
      format.js
    end
  end

  def update
    @followup.safe_attributes = params[:followup] || {}

    if @followup.save
      flash[:notice] = l(:notice_successful_update)
      respond_to do |format|
        format.html { redirect_to followups_path }
        format.js
        format.api { render action: 'show', status: :ok, location: followup_url(@followup) }
      end
    else
      respond_to do |format|
        format.html { render action: 'edit' }
        format.js { render action: 'edit' }
        format.api { render_validation_errors(@followup) }
      end
    end
  end

  def destroy
    @followup.destroy
    flash[:notice] = l(:notice_successful_delete)

    respond_to do |format|
      format.html { redirect_to followups_path }
      format.api { render_api_ok }
    end
  end

  private

  def find_followup
    @followup = Followup.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render_404
  end

  def check_permission(permission)
    allowed = User.current.allowed_to?(permission, nil, global: true) ||
              User.current.allowed_to?(:manage_followups, nil, global: true)
    render_403 unless allowed
  end

  def csv_columns
    Followup.column_names - %w[id created_by_id]
  end

  def followups_to_csv(followups)
    CSV.generate do |csv|
      csv << (csv_columns.map {|column| Followup.human_attribute_name(column)} + [Followup.human_attribute_name('creator')])
      followups.each do |followup|
        csv << (csv_columns.map {|column| followup.public_send(column)} + [followup.creator_name])
      end
    end
  end
end
