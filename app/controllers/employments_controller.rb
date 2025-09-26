# encoding: utf-8
class EmploymentsController < ApplicationController
  before_filter :authenticate_user!
  before_filter :init_object, only: [:update, :destroy]

  def update
    authorize! :pause_or_restart_memberships, Library

    if ! @employment.user.ad_hoc? && can?(:pause_or_restart_memberships, @employment.user)
      if @employment.active?
        MembershipPausedConfirmationMailWorker.perform_async(@employment.user.id, @employment.library.id)
        flash[:notice] = 'employments.paused'._
        LogWorker.program @current_library, 'pause', subject: @current_user_or_adhoc, _object: @employment, recipient: @employment.user
        @employment.pause!
      else
        MembershipRestartedConfirmationMailWorker.perform_async(@employment.user.id, @employment.library.id)
        flash[:notice] = 'employments.reactivated'._
        LogWorker.program @current_library, 'activate', subject: @current_user_or_adhoc, _object: @employment, recipient: @employment.user
        @employment.activate!
      end
    end
    redirect_options = params[:from_users] ? { activate_tab: LibrariesController::TAB_USERS } : nil
    redirect_to library_path(@employment.library, redirect_options)
  end

  def destroy
    authorize! :delete_memberships, Library

    if can?(:delete_memberships, @employment.user)
      MembershipDeletedConfirmationMailWorker.perform_async(@employment.user.id, @employment.library.id)
      @employment.destroy_and_cleanup!
      LogWorker.program @current_library, 'delete', subject: @current_user_or_adhoc, _object: @employment, recipient: @employment.user
      flash[:notice] = 'employments.deleted'._(library: @employment.library.name, user: @employment.user.name)
    end

    redirect_options = params[:from_users] ? { activate_tab: LibrariesController::TAB_USERS } : nil
    redirect_to library_path(@employment.library, redirect_options)
  end

  protected

  def init_object
    @employment = Employment.find(params[:id])
  end
end
