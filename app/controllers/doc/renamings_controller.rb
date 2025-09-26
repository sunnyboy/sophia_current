# encoding: utf-8
class  Doc::RenamingsController < ApplicationController
  include InitDocMixin
  before_filter :init_parent

  def update
    authorize! :rename_document, DocumentBase

    if params[:document] && params[:document][:public_name]
      @doc.public_name = params[:document][:public_name]
      LogWorker.program @current_library, 'rename', subject: @current_user_or_adhoc, _object: @doc
      @doc.save

      DocumentIndexerWorker.perform_async(@doc.id, nil, @current_library.id)
    end
    redirect_to edit_doc_path(@doc, activate_tab: DocsController::TAB_DETAILS, grid_state_id: params[:grid_state_id], gl: params[:gl]), notice: 'docs.renamed'._
  end
end
