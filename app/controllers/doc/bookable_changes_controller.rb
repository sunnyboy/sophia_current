# encoding: utf-8
class  Doc::BookableChangesController < ApplicationController
  include InitDocMixin
  include CheckAccessForAjaxActionMixin

  before_filter :init_parent

  def update
    check_access_for_ajax_action(:change_bookable) do
      if params[:document] && params[:document][:bookable]
        @doc.bookable = params[:document][:bookable] == '1'
        LogWorker.program @current_library, 'edit', subject: @current_user_or_adhoc, _object: @doc
        @doc.save
      end
      render nothing: true
    end
  end
end
