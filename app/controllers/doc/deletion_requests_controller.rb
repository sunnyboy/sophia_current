# encoding: utf-8
class  Doc::DeletionRequestsController < ApplicationController
  include InitDocMixin

  before_filter :init_parent

  def destroy
    authorize! :manage, DeletionRequest

    if params[:id] && (request = DeletionRequest.find_by_id(params[:id]))
      request.destroy_and_recalculate_document
      LogWorker.program @current_library, 'ignore', subject: @current_user_or_adhoc, _object: request, recipient: request.user
      flash[:notice] = 'deletion_requests.ignored'._
    end

    comeback = params[:cb] || edit_doc_path(@doc,
                                            activate_tab:  DocsController::TAB_ADMIN,
                                            grid_state_id: params[:grid_state_id],
                                            gl:            params[:gl]
                              )

    redirect_to comeback
  end
end
