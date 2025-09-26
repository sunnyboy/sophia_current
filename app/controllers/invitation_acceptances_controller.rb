# encoding: utf-8
class InvitationAcceptancesController < ApplicationController
  def show
    if user_signed_in?
      redirect_to :root, notice: 'misc.already_logged_in'._
      return
    end
    if params[:id]
      if (invitation = Invitation.pending.find_by_code(params[:id]))
        LogWorker.program invitation.library, 'click_on', _object: invitation
        invitation.update_attribute(:arrived_to_site_at, Time.zone.now)
        session[:invitation] = invitation.code
      else
        if invitation = Invitation.find_by_code(params[:id])
          LogWorker.program @current_library, 'is_clicked_on_being_used_up', _object: invitation
          flash[:alert] = 'invitations.used'._
        elsif invitation = Invitation.only_deleted.find_by_code(params[:id])
          LogWorker.program @current_library, 'is_clicked_on_being_deleted', _object: invitation
          flash[:alert] = 'invitations.expired'._
        else
          flash[:alert] = 'invitations.non_existant'._
        end
      end
    end
    redirect_to new_registration_path(:user)
  end
end
