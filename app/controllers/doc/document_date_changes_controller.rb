# encoding: utf-8
class  Doc::DocumentDateChangesController < ApplicationController
  include InitDocMixin
  include CheckAccessForAjaxActionMixin

  before_filter :init_parent

  def update
    check_access_for_ajax_action(:assign_document_dates) do
      if params[:document]
        if document_date = params[:document][:document_date]
          BetterDateParsing.parse(document_date) do |date|
            @doc.document_date = date
            LogWorker.program @current_library, 'edit', subject: @current_user_or_adhoc, _object: @doc
            @doc.calculate_filled_not_filled
            @doc.save
          end
        end
      end

      render nothing: true
    end
  end
end
