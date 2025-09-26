# encoding: utf-8
class ContactsController < ApplicationController
  include CheckCurrentLibraryMixin
  include ChangeGlobalOrLibraryScopeMixin

  before_filter :authenticate_user!
  before_filter :check_current_library, only: [:new, :index, :create]
  before_filter :init_contact, only: [:edit, :update, :destroy]

  def index
    authorize! :manage, Contact
    init_grid
  end

  def new
    authorize! :manage, Contact
    @contact = Contact.new

    respond_to do |format|
      format.js do
        if params[:name]
          @contact.company_name = params[:name]
        end

        render 'contacts/new_in_modal_window', layout: nil, content_type: 'text/html'
      end

      format.html
    end
  end

  def create
    authorize! :manage, Contact
    @contact = Contact.new(params[:contact])

    unless can?(:control_global_attribute_scope, Library) && params[:global_scope]
      @contact.library = @current_library
    end

    if contact_save_res = @contact.save
      LogWorker.program @current_library, 'create', _object: @contact, subject: @current_user_or_adhoc
    end

    respond_to do |format|
      format.js do
        if contact_save_res
          render json: [[@contact.id, @contact.name]].to_json
        else
          render 'contacts/new_in_modal_window', layout: nil, content_type: 'text/html'
        end
      end

      format.html do
        if contact_save_res
          if @contact.thumbnail_key
            if @contact.thumbnail_key?
              tth = TemporaryThumbnailHolder.new_for_thumbnail_key(@current_user, @contact.thumbnail_key)
              @contact.move_thumbnail_from_another_thumbnailable tth
            end
            @contact.save
          end
          LogWorker.program @current_library, 'create', _object: @contact, subject: @current_user_or_adhoc
          redirect_to contacts_path, notice: 'contacts.added'._
        else
          init_grid
          render 'new'
        end
      end
    end
  end

  def destroy
    authorize! :manage, Contact
    LogWorker.program @current_library, 'delete', _object: @contact, subject: @current_user_or_adhoc
    if @contact.destroy
      flash[:notice] = 'contacts.deleted'._
    end
    redirect_to contacts_path
  end

  def update
    authorize! :manage, Contact
    @contact.update_attributes params[:contact]

    change_global_or_library_scope(@contact)

    if @contact.save
      LogWorker.program @current_library, 'edit', _object: @contact, subject: @current_user_or_adhoc
      redirect_to contacts_path, notice: 'contacts.updated'._
    else
      init_grid
      render 'edit'
    end
  end

  def edit
    authorize! :manage, Contact
    @contact = Contact.find(params[:id])
  end

  protected

  def init_contact
    @contact = Contact.find(params[:id])

    if @contact.library_id && ! try_to_load_library_of_an_object_and_redirect_if_failed(@contact)
      return false
    end

  end

  def init_grid

    conditions = if @current_library.global_attribute_scope
      ['contacts.library_id = ? or contacts.library_id is null', @current_library.id]
    else
      ['contacts.library_id = ?', @current_library.id]
    end

    @contacts_grid = initialize_grid(Contact,
      conditions: conditions,
      order:      'contacts.first_name'
    )

  end
end
