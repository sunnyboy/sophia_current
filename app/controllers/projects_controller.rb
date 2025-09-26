# encoding: utf-8
class ProjectsController < ApplicationController
  include CheckCurrentLibraryMixin
  include ChangeGlobalOrLibraryScopeMixin

  before_filter :authenticate_user!
  before_filter :check_current_library, only: [:new, :index, :create]
  before_filter :init_project, only: [:edit, :update, :destroy]

  def index
    authorize! :manage, Project
    init_grid
  end

  def new
    authorize! :manage, Project
    @project = Project.new

    respond_to do |format|
      format.js do
        if params[:name]
          @project.name = params[:name]
        end

        render 'projects/new_in_modal_window', layout: nil, content_type: 'text/html'
      end

      format.html
    end
  end

  def create
    authorize! :manage, Project
    @project = Project.new(params[:project])

    unless can?(:control_global_attribute_scope, Library) && params[:global_scope]
      @project.library = @current_library
    end

    if project_save_res = @project.save
      LogWorker.program @current_library, 'create', _object: @project, subject: @current_user_or_adhoc
    end

    respond_to do |format|
      format.js do
        if project_save_res
          render json: [[@project.id, @project.code_and_name]].to_json
        else
          render 'projects/new_in_modal_window', layout: nil, content_type: 'text/html'
        end
      end

      format.html do
        if project_save_res
          redirect_to projects_path, notice: 'projects.added'._
        else
          init_grid
          render 'new'
        end
      end
    end
  end

  def destroy
    authorize! :manage, Project
    LogWorker.program @current_library, 'delete', _object: @project, subject: @current_user_or_adhoc
    if @project.destroy
      flash[:notice] = 'projects.deleted'._
    end
    redirect_to :back
  end

  def update
    authorize! :manage, Project
    @project.update_attributes params[:project]

    change_global_or_library_scope(@project)

    if @project.save
      LogWorker.program @current_library, 'edit', _object: @project, subject: @current_user_or_adhoc
      redirect_to projects_path, notice: 'projects.updated'._
    else
      render 'edit'
    end
  end

  def edit
    authorize! :manage, Project
  end

  protected

  def init_project
    @project = Project.find(params[:id])

    if @project.library_id && ! try_to_load_library_of_an_object_and_redirect_if_failed(@project)
      return false
    end
  end

  def init_grid

    conditions = if @current_library.global_attribute_scope
      ['projects.deleted_at is null and (projects.library_id = ? or projects.library_id is null)', @current_library.id]
    else
      ['projects.deleted_at is null and projects.library_id = ?', @current_library.id]
    end

    @projects_grid = initialize_grid(Project,
      conditions: conditions,
      order:      'projects.name',
      include:    :contact
    )
  end
end
