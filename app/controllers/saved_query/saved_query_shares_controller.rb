# encoding: utf-8
class  SavedQuery::SavedQuerySharesController < ApplicationController
  before_filter :init_parent, only: [:destroy, :create]

  def create
    authorize! :share_saved_query, SavedQuery

    if max = @current_user.maximum_number_of_authored_query_shares_for_library_reached?(@current_library)
      redirect_to :back, alert: 'saved_queries.maximum_number_of_authored_query_shares_for_library_reached'._(n: max)
      return
    end

    if params[:share]

      free_input = params[:share][:share_to] ? params[:share][:share_to].strip : nil

      message = params[:share][:message]

      dynamic = params[:share][:dynamic] == '1'

      if params[:share][:user_id]
        user = User.non_ad_hoc.find_by_id(params[:share][:user_id])
      end

      if user

        if max = user.maximum_number_of_received_query_shares_for_library_reached?(@current_library)
          redirect_to :back, alert: 'saved_queries.maximum_number_of_received_query_shares_for_library_reached'._(n: max, user: user.name)
          return
        end

        share = SavedQueryShare.share(@current_user, user, @sq, message: message, dynamic: dynamic)

        SqSharedMailWorker.perform_async(share.id)

        flash[:notice] = 'saved_queries.shared'._(sq: @sq.name, user: user.name)

        LogWorker.program @current_library, 'sq_share', subject: @current_user_or_adhoc, _object: @sq, recipient: user

        flash[:dont_show_number_of_shares_for_user] = user.id

      elsif free_input.valid_email?
        share = SavedQueryShare.ad_hoc_share(@current_user, free_input, @sq, message, dynamic)

        SqSharedMailWorker.perform_async(share.id)

        flash[:notice] = 'saved_queries.shared'._(sq: @sq.name, user: free_input)

        LogWorker.program @current_library, 'ad_hoc_sq_share', subject: @current_user_or_adhoc, _object: @sq, recipient: share.user

        flash[:dont_show_number_of_shares_for_user] = share.user.id

      end

    end

    redirect_to(
      request.referer +
      '&activate_tab=%23' + SavedQueriesController::TAB_SHARING[1..-1]
    )
  end

  def destroy
    if params[:id] && (sq_share = @sq.saved_query_shares.find_by_id(params[:id])) &&
       can?(:revoke_saved_query_share, sq_share)

      if sq_share.revoke
        flash[:notice] = 'saved_query_shares.revoked'._(sq: @sq.name, user: sq_share.user.name)

        LogWorker.program @current_library, 'sq_share_revoke', subject: @current_user_or_adhoc, _object: @sq, recipient: sq_share.user

        SqShareRevokedMailWorker.perform_async(@current_library.id, @sq.id, sq_share.user.id)
      else
        flash[:alert] = 'saved_query_shares.could_not_be_revoked'._(sq: @sq.name, user: sq_share.user.name)
      end

    end

    redirect_to(
      request.referer +
      '&activate_tab=%23' + SavedQueriesController::TAB_SHARING[1..-1]
    )
  end

  def init_parent
    @sq = SavedQuery.find(params[:saved_query_id])
  end
end
