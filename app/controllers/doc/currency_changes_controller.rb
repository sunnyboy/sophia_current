# encoding: utf-8
class  Doc::CurrencyChangesController < ApplicationController
  include InitDocMixin
  include CheckAccessForAjaxActionMixin

  before_filter :init_parent

  def update
    check_access_for_ajax_action(:change_currency) do
      change = false
      if params[:document] && params[:document][:currency]
        @doc.currency = params[:document][:currency]
        change = true
      end

      if change
        LogWorker.program @current_library, 'edit', subject: @current_user_or_adhoc, _object: @doc
        @doc.save
      end
    end

    render nothing: true
  end
end
