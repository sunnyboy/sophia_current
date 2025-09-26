# encoding: utf-8
class  Doc::BookingReferenceChangesController < ApplicationController
  include InitDocMixin
  include CheckAccessForAjaxActionMixin

  before_filter :init_parent

  def update
    check_access_for_ajax_action(:change_booking_reference) do
      if params[:document] && params[:document][:booking_reference]
        @doc.booking_reference = params[:document][:booking_reference]
        LogWorker.program @current_library, 'edit', subject: @current_user_or_adhoc, _object: @doc
        @doc.save

        DocumentIndexerWorker.perform_async(@doc.id, nil, @current_library.id)
      end

      render nothing: true
    end
  end
end
