# encoding: utf-8
class  Doc::ReferenceChangesController < ApplicationController
  include InitDocMixin
  include CheckAccessForAjaxActionMixin
  before_filter :init_parent

  def update
    check_access_for_ajax_action(:change_reference) do
      if params[:document] && params[:document][:reference]
        LogWorker.program @current_library, 'edit', subject: @current_user_or_adhoc, _object: @doc
        @doc.reference = params[:document][:reference]
        @doc.save

        DocumentIndexerWorker.perform_async(@doc.id, nil, @current_library.id)
      end

      render nothing: true
    end
  end
end
