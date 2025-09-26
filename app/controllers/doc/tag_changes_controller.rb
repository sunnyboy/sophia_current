# encoding: utf-8
class  Doc::TagChangesController < ApplicationController
  include InitDocMixin
  include CheckAccessForAjaxActionMixin

  before_filter :init_parent

  def update
    check_access_for_ajax_action(:assign_tags) do
      if params[:document] && params[:document][:tag_list]
        LogWorker.program @current_library, 'edit', subject: @current_user_or_adhoc, _object: @doc

        # @doc.tag_list = params[:document][:tag_list]

        @current_library.tag(@doc,
                             with: params[:document][:tag_list],
                             on:   :tags)

        @doc.save
        TagsCleaner.clean
      end

      render nothing: true
    end
  end
end
