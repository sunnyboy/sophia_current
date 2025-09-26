# encoding: utf-8
class  Doc::PropertyDowngradesController < ApplicationController
  include InitDocMixin

  before_filter :init_parent

  def update
    authorize! :downgrade, @doc

    @doc = @doc.downgrade_to_file!
    LogWorker.program @current_library, 'downgrade_to_file', subject: @current_user_or_adhoc, _object: @doc
    redirect_to edit_doc_path(@doc, grid_state_id: params[:grid_state_id], gl: params[:gl]), notice: 'docs.properties_removed'._
  end
end
