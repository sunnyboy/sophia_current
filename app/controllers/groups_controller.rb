# encoding: utf-8
class GroupsController < ApplicationController
  include CheckCurrentLibraryMixin

  before_filter :authenticate_user!
  before_filter :check_current_library, only: [:new, :index, :create]
  before_filter :init_group, only: [:edit, :update, :destroy]

  def index
    authorize! :manage, Group
    init_grid
  end

  def new
    authorize! :manage, Group
    @group = Group.new
  end

  def create
    authorize! :manage, Group
    @group = Group.new(params[:group])
    @group.library = @current_library
    if @group.save
      LogWorker.program @current_library, 'create', _object: @group, subject: @current_user_or_adhoc
      redirect_to edit_group_path(@group), notice: 'groups.added'._
    else
      init_grid
      render 'new'
    end
  end

  def destroy
    authorize! :manage, Group
    LogWorker.program @current_library, 'delete', _object: @group, subject: @current_user_or_adhoc
    if @group.destroy
      flash[:notice] = 'groups.deleted'._
    end
    redirect_to groups_path
  end

  def update
    authorize! :manage, Group
    @group.name = params[:group][:name]
    success = if @group.save
      LogWorker.program @current_library, 'edit', _object: @group, subject: @current_user_or_adhoc
      @group.check_new_or_deleted_users do
        if params['users']
          @group.users = User.find(params['users'])
        else
          @group.users = []
        end
      end
      true
    else
      false
    end

    respond_to do |format|
      format.html do
        if success
          redirect_to edit_group_path(@group), notice: 'groups.updated'._
        else
          init_ass_lists
          render 'edit'
        end
      end
      format.js do
        render nothing: true
      end
    end
  end

  def edit
    authorize! :manage, Group
    init_ass_lists
  end

  protected

  def init_ass_lists
    @this_group_users = @group.users
    @all_users = @current_library.users.non_ad_hoc - @this_group_users
    @select_size = [[@all_users.size, @this_group_users.size].max, 10].min
  end

  def init_group
    @group = Group.find(params[:id])
    return false unless try_to_load_library_of_an_object_and_redirect_if_failed(@group)
  end

  def init_grid
    if @current_library.groups.count > 0
      @groups_grid = initialize_grid(Group,
                                     conditions: ['groups.library_id = ?', @current_library.id],
                                     order: 'groups.name'
      )
    end
  end
end
