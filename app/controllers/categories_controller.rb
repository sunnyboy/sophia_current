# encoding: utf-8
class CategoriesController < ApplicationController
  include CheckCurrentLibraryMixin

  before_filter :authenticate_user!
  before_filter :check_current_library, only: [:new, :index, :create]
  before_filter :init_category, only: [:edit, :update, :destroy]

  include ChangeGlobalOrLibraryScopeMixin

  def index
    authorize! :manage, Category
    init_grid
  end

  def new
    authorize! :manage, Category
    @category = Category.new

    respond_to do |format|
      format.js do
        if params[:name]
          @category.name = params[:name]
        end

        render 'categories/new_in_modal_window', layout: nil, content_type: 'text/html'
      end

      format.html
    end
  end

  def create
    authorize! :manage, Category
    @category = Category.new(params[:category])

    unless can?(:control_global_attribute_scope, Library) && params[:global_scope]
      @category.library = @current_library
    end

    if category_save_res = @category.save
      LogWorker.program @current_library, 'create', _object: @category, subject: @current_user_or_adhoc
    end

    respond_to do |format|
      format.js do
        if category_save_res
          render json: [[@category.id, @category.code_and_name]].to_json
        else
          render 'categories/new_in_modal_window', layout: nil, content_type: 'text/html'
        end
      end

      format.html do
        if category_save_res
          redirect_to categories_path, notice: 'categories.added'._
        else
          init_grid
          render 'new'
        end
      end
    end
  end

  def destroy
    authorize! :manage, Category
    LogWorker.program @current_library, 'delete', _object: @category, subject: @current_user_or_adhoc
    if @category.destroy
      flash[:notice] = 'categories.deleted'._
    end
    redirect_to categories_path
  end


  def update
    authorize! :manage, Category
    @category.update_attributes params[:category]

    change_global_or_library_scope(@category)

    if @category.save
      LogWorker.program @current_library, 'edit', _object: @category, subject: @current_user_or_adhoc
      redirect_to categories_path, notice: 'categories.updated'._
    else
      init_grid
      render 'index'
    end
  end

  def edit
    authorize! :manage, Category
  end

  protected

  def init_category
    @category = Category.find(params[:id])

    if @category.library_id && ! try_to_load_library_of_an_object_and_redirect_if_failed(@category)
      return false
    end
  end

  def init_grid

    conditions = if @current_library.global_attribute_scope
      ['categories.deleted_at is null and (categories.library_id = ? or categories.library_id is null)', @current_library.id]
    else
      ['categories.deleted_at is null and categories.library_id = ?', @current_library.id]
    end

    @categories_grid = initialize_grid(Category,
      conditions: conditions,
      order: 'categories.name'
    )

  end
end
