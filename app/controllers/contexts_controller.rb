# encoding: utf-8
class ContextsController < ApplicationController
  before_filter :authenticate_user!

  def update
    if params[:library_id] && library = Library.find_by_id(params[:library_id])
      logger.debug("library context: library context changed to: #{library.name}")

      session[:current_library_id] = library.id

      flash[:notice] = 'navigation.library_changed'._(library: library.name)
    else
      logger.error("library context: invalid attempt to change library context: #{params.inspect}")
    end

    # redirect_to :back
    redirect_to docs_path
  end
end
