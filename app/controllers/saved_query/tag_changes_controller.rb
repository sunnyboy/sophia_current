# encoding: utf-8
class SavedQuery::TagChangesController < ApplicationController
  include SavedQuery::SqInitMixin

  before_filter :authenticate_user!
  before_filter :init_saved_query

  def update
    authorize! :modify_saved_query, @sq

    if params[:saved_query] && params[:saved_query][:tag_list]

      LogWorker.program(
        @current_library,
        'edit',
        subject: @current_user_or_adhoc,
        _object: @sq)

      @sq.library.tag(@sq,
                      with: params[:saved_query][:tag_list],
                      on:   :category_tags)

      @sq.save!
      TagsCleaner.clean
    end

    render nothing: true
  end
end
