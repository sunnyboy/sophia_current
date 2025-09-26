# encoding: utf-8
class  Doc::TimeChangesController < ApplicationController
  include InitDocMixin
  include CheckAccessForAjaxActionMixin

  before_filter :init_parent

  def update
    check_access_for_ajax_action(:change_time) do
      if params[:document] &&
         (time = params[:document][:time]) &&
         time_tuple = DocumentTimeFormatter.parse(time)

        LogWorker.program @current_library, 'edit', subject: @current_user_or_adhoc, _object: @doc

        @doc.time_hours   = time_tuple[0]
        @doc.time_minutes = time_tuple[1]
        @doc.save
      end

      render nothing: true
    end
  end
end
