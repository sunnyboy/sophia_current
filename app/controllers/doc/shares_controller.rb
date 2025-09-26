# encoding: utf-8
class  Doc::SharesController < ApplicationController
  include InitDocMixin
  include Doc::CommonShareRoutines

  before_filter :init_parent, only: [:destroy, :create]

  def update
  end

  def create
    authorize! :share, @doc

    message, user, other_library = find_target_user_or_share_ad_hoc do |target_email, message|
      # AD HOC Sharing!!!
      case share = share_ad_hoc(@current_user, @doc, target_email, message)
      when :already_adhoc_shared
        flash[:alert] = 'ad_hoc_shares.already_adhoc_shared'._(email: target_email)
      when :cannot_share_adhoc
        flash[:alert] = 'ad_hoc_shares.cannot_share_adhoc'._
      else
        flash[:notice] = 'ad_hoc_shares.adhoc_shared'._(email: share.user.email)
      end
    end

    if user

      case share = share_to_normal_user(@current_user, @current_library, @doc, user, other_library, message)
      when :cannot_share_private_doc
        flash[:alert] = 'shares.cannot_share_private_doc'._
      when :cannot_share
        flash[:alert] = 'shares.cannot_share'._(doc: @doc.name, user: user.name)
      when :already_shared
        flash[:alert] = 'shares.already_shared'._(doc: @doc.name, user: user.name)
      when :deletion_request_present
        flash[:alert] = 'shares.deletion_request_present'._(doc: @doc.name)
      else
        flash[:notice] = 'shares.shared'._(doc: @doc.name, user: user.name)
      end

    end
    redirect_to edit_doc_path(@doc, activate_tab: DocsController::TAB_SHARING, grid_state_id: params[:grid_state_id], gl: params[:gl])
  end

  def destroy
    if params[:id] && (user = User.find_by_id(params[:id]))
      if Share.revoke(user, @doc) { |share| can? :revoke, share }
        FileSharedEventWorker.program_async_task(:revoke, @current_library, @current_user, user, @doc) # explicit
        flash[:notice] = 'shares.revoked'._(doc: @doc.name, user: user.name)
        LogWorker.program @current_library, 'share_revoke', subject: @current_user_or_adhoc, _object: @doc, recipient: user
      else
        flash[:alert] = 'shares.could_not_be_revoked'._(doc: @doc.name, user: user.name)
      end
    end
    redirect_to edit_doc_path(@doc, activate_tab: DocsController::TAB_SHARING, grid_state_id: params[:grid_state_id], gl: params[:gl])
  end
end
