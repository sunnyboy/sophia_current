# encoding: utf-8
# USER:

# 10) Link to a document while not logged in
# 11) Link to a document while in session in the same library
# 12) Link to a document while in session but not in the same library

class DocumentEmailRedirectionsController < ApplicationController
  before_filter :authenticate_user!

  def show
    if params[:id] && document = DocumentBase.find_by_id(params[:id])

      context_switch_if_needed document.library

      redirect_to doc_path(document)
    else
      redirect_to libraries_path
    end
  end
end
