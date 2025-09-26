# encoding: utf-8
class ZipRequestsController < ApplicationController
  include CheckCurrentLibraryMixin

  before_filter :authenticate_user_or_ad_hoc!
  before_filter :check_current_library

  def create
    if params[:grid_state_id] && gs = GridState.where(id: params[:grid_state_id]).find(:first)

      gs.enter_navigation

      bytes = ZipRequest.count_size_of_files(gs.ids)

      response, role, limit =  ZipRequest.allowed_for(@current_user_or_adhoc, @current_library, bytes)

      if response
        ZipRequest.save_and_start_processing(@current_user_or_adhoc, gs.ids, @current_library)
        flash[:notice] = 'zip_requests.you_will_receive_notification'._
      else
        flash[:alert] = 'zip_requests.exceeded'._(mb: limit)
      end

    end

    redirect_to :back
  end
end
