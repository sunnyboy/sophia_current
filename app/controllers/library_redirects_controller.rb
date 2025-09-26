# encoding: utf-8
class LibraryRedirectsController < ApplicationController
  before_filter :authenticate_user!

  def show
    if params[:id] && library = Library.find_by_id(params[:id])
      context_switch_if_needed library
      redirect_to library_path(library)
    else
      redirect_to libraries_path
    end
  end
end
