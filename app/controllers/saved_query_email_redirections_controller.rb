# encoding: utf-8
# AD-HOC USER:
# 1)  Link to an SQ while not in session
# 2)  Link to an SQ while in session in the same library
# 3)  Link to an SQ while in session but not in the same library

# USER:
# 7)  Link to an SQ while not logged in
# 8)  Link to an SQ while logged in in the same library
# 9)  Link to an SQ while logged in but not in the same library

class SavedQueryEmailRedirectionsController < ApplicationController
  include AdHocAccessCheckMixin

  def show
    # AD-HOC OR ORDINARY session already present
    saved_query = if @current_user_or_adhoc && params[:id] && (sq = SavedQuery.where(id: params[:id]).find(:first))

      if sq.library != @current_library
        forced_context_switch_to sq.library
        flash[:notice] = 'navigation.library_changed'._(library: sq.library.name)
      end

      sq

    # Creating a new AD-HOC session
    elsif params[:code] &&
          params[:user_id] &&
          params[:id] &&
          (sq = SavedQuery.find(params[:id])) &&
          share = SavedQueryShare.where(ad_hoc_code: params[:code])
                  .where(saved_query_id: sq.id)
                  .where(user_id: params[:user_id]).find(:first)

      session[:ad_hoc_session] = share.user.id

      forced_context_switch_to share.saved_query.library

      LogWorker.program share.saved_query.library, 'start_ad_hoc_session_via_sq', subject: share.user

      sq

        end

    redirect_to(saved_query ? strict_query_docs_path(saved_query, saved_query.to_params) : libraries_path)
  end
end
