# encoding: utf-8
class  Doc::DropboxLinkChangesController < ApplicationController
  include InitDocMixin
  include CheckAccessForAjaxActionMixin

  before_filter :init_parent

  def update
    check_access_for_ajax_action(:change_dropbox_link) do
      if params[:document] && params[:document][:dropbox_link]
        LogWorker.program @current_library, 'edit', subject: @current_user_or_adhoc, _object: @doc
        @doc.dropbox_link = params[:document][:dropbox_link]
        @doc.save
      end

      render nothing: true
    end
  end
end
