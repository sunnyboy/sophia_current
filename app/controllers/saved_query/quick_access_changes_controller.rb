# encoding: utf-8
class SavedQuery::QuickAccessChangesController < ApplicationController
  before_filter :authenticate_user_or_ad_hoc!

  def update
    if params[:saved_query_id] &&
       (share = @current_user_or_adhoc.saved_query_shares.find_by_id(params[:saved_query_id])) &&
       params[:v] &&
       (params[:v] == 'false' || params[:v] == 'true')

      share.quick_access = eval(params[:v])
      share.save
    end

    render nothing: true
  end
end
