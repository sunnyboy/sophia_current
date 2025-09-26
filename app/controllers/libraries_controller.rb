# encoding: utf-8
class LibrariesController < ApplicationController
  before_filter :authenticate_user!

  include InitInvitationsGridMixin
  include AutoSharingInitMixin

  TAB_INVITATIONS         = '#tab-invitations'
  TAB_USERS               = '#tab-users'
  TAB_COMPANY_EDIT        = '#tab-library-edit'
  TAB_COMPANY_SOFT_DELETE = '#tab-library-soft-delete'
  TAB_COMPANY_AUTOSHARING = '#tab-library-autosharing'
  TAB_COMPANY_UPLOAD      = '#tab-library-upload'
  TAB_COMPANY_DOCS        = '#tab-library-docs'

  def index
    respond_to do |format|
      format.html do
        remove_library_context
        @library = Library.new
      end
      format.json do
        library = if params[:library]
          if params[:library][:name]
            Library.where(name: params[:library][:name]).find(:first)
          elsif params[:library][:code]
            Library.where(code: params[:library][:code]).find(:first)
                    end
        end

        render json: if library
          if params[:id].present? && library.id == params[:id].to_i
            42 # TO DO: change this POS
          else
            true
          end
        else
          false
        end
      end
    end
  end

  def show
    respond_to do |format|
      format.json do
        library = Library.find(params[:id])
        switch_context_if_needed library
        res = library.find_matching_users(params[:s]).map { |u| [u.id, u.name] }
        render json: res
      end
      format.html do
        @show_edit_tab = flash[:show_edit_tab]
        @show_docs_tab = params[:show_docs_tab]
        @library = Library.find(params[:id])
        switch_context_if_needed @library
        init_autoshare_assignment_lists_for_employments
        init_autoshare_assignment_lists_for_groups
        if current_user.is_actively_employed_at?(@library)
          @invitation = Invitation.new
          init_invitations_grid
        else
          redirect_to libraries_path
        end
      end
    end
  end

  def destroy
    library = Library.find(params[:id])
    if current_user.is_admin_for?(library)
      authorize! :delete_library, Library

      LogWorker.program(library, 'delete', { _object: library, subject: @current_user_or_adhoc }, false)

      LibraryRemovalWorker.perform_async(library.id)

    else
      # TO DO: add can?
      current_user.employment_for(library).pause!
      LogWorker.program @current_library, 'soft_delete', _object: @library, subject: @current_user_or_adhoc

    end
    remove_library_context
    redirect_to libraries_path, notice: 'libraries.deleted'._(library: library.name)
  end

  def update
    authorize! :edit_library_profile, Library

    flash[:show_edit_tab] = @show_edit_tab = true

    @library = Library.find(params[:id])

    if @library && current_user.is_admin_for?(@library)
      if @library.update_attributes(strong_params(params[:library]))
        LogWorker.program @current_library, 'update', _object: @library, subject: @current_user_or_adhoc
        redirect_to library_path(@library, activate_tab: TAB_COMPANY_EDIT), notice: 'libraries.updated'._
      else
        flash.now[:alert] = 'fix_errors'._
        @active_tab = LibrariesController::TAB_COMPANY_EDIT
        @invitation = Invitation.new
        init_autoshare_assignment_lists_for_employments
        init_autoshare_assignment_lists_for_groups
        render 'show'
      end
    else
      redirect_to library_path(@library, activate_tab: TAB_COMPANY_EDIT)
    end
  end


  def create
    authorize! :create_library, Library
    @library = current_user.build_library(strong_params(params[:library]))

    # user without this flag can never create with this flag
    unless can?(:control_global_attribute_scope, Library)
      @library.global_attribute_scope = false
    end

    if @library.valid?
      LogWorker.program @current_library, 'create', _object: @library, subject: @current_user_or_adhoc
      redirect_to library_path(@library), notice: 'libraries.added'._
    else
      flash.now[:alert] = 'fix_errors'._
      render 'index'
    end
  end

  protected

  def strong_params(params)
    if ! can?(:control_global_attribute_scope, Library) && params[:library]
      params[:library].delete(:global_attribute_scope)
    end
    params
  end

  def switch_context_if_needed(library)
    if library != @current_library
      forced_context_switch_to library
    end
  end
end
