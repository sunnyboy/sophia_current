# encoding: utf-8
class Doc::DeliveryDateChangesController < ApplicationController
  include InitDocMixin
  include CheckAccessForAjaxActionMixin

  before_filter :init_parent

  def update
    check_access_for_ajax_action(:assign_delivery_dates) do
      if params[:document]
        if delivery_date = params[:document][:delivery_date]

          BetterDateParsing.parse(delivery_date) do |date|
            @doc.delivery_date = date
            LogWorker.program @current_library, 'edit', subject: @current_user_or_adhoc, _object: @doc
            @doc.save
          end
        end
      end

      render nothing: true
    end
  end
end
