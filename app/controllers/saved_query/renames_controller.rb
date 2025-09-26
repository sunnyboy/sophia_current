# encoding: utf-8
class SavedQuery::RenamesController < ApplicationController
  include SavedQuery::SqInitMixin

  before_filter :authenticate_user!
  before_filter :init_saved_query

  def create
    authorize! :modify_saved_query, @sq

    response  = if params[:value]

      LogWorker.program(
        @current_library,
        'edit',
        subject: @current_user_or_adhoc,
        _object: @sq)

      @sq.name = params[:value]
      @sq.save ? { value: @sq.name } : { error: true }
    end

    render json: response
  end
end
