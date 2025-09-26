# encoding: utf-8
class InvitationsController < ApplicationController
  include InitInvitationsGridMixin
  include AutoSharingInitMixin

  before_filter :authenticate_user!
  before_filter :init_object, only: [:update, :destroy]
  before_filter :init_parent_object

  def create
    authorize! :invite_users, Library

    @invitation = Invitation.new(params[:invitation])

    if @invitation.role && !Employment.changeable_roles_for(@current_employment.role, @current_user_or_adhoc.super_admin).index(@invitation.role)
      @invitation.role = Employment::ROLES[:reader]
    end

    @invitation.invited_by = current_user
    @invitation.library = @library

    if @invitation.save

      if user = @invitation.try_to_find_exisiting_user_in_other_libraries_and_link
        LinkedToLibraryConfirmationMailWorker.perform_async(@invitation.id, @library.id)
        LogWorker.program @current_library, 'invite_from_another_library', subject: @current_user_or_adhoc, _object: user, cause: @invitation
        redirect_to library_path(@library), flash: { notice: 'invitations.invitation_automatically_completed'._(email: @invitation.email, library: @invitation.library.name) }
      else
        InvitationMailWorker.perform_async(@invitation.id, @library.id)
        LogWorker.program @current_library, 'create', subject: @current_user_or_adhoc, _object: @invitation
        redirect_to library_path(@library), flash: { notice: 'invitations.invitation_sent'._ }
      end
    else
      init_invitations_grid
      init_autoshare_assignment_lists_for_employments
      init_autoshare_assignment_lists_for_groups

      flash.now[:alert] = 'fix_errors'._
      render 'libraries/show'
    end
  end

  def update
    authorize! :resend_invitations, Library

    if @invitation.completed_at
      redirect_to library_path(@library), alert: 'invitations.cannot_resend_completed_invitation'._
    elsif @invitation.invitee && @invitation.invitee.ad_hoc?
      redirect_to library_path(@library)
    else
      InvitationMailWorker.perform_async(@invitation.id, @library.id)
      redirect_to library_path(@library), notice: 'invitations.confirmation_email_resent'._
    end
  end

  def destroy
    authorize! :revoke_invitations, Library

    if @invitation.completed_at
      redirect_to library_path(@library), alert: 'invitations.cannot_revoke_completed_invitation'._
    elsif @invitation.invitee && @invitation.invitee.ad_hoc?
      redirect_to library_path(@library)
    else
      if @invitation.destroy
        flash[:notice] = 'invitations.revoked'._
      end
      redirect_to library_path(@library)
    end
  end

  protected

  def init_object
    @invitation = Invitation.find(params[:id])
  end

  def init_parent_object
    @library = Library.find(params[:library_id])
  end
end
