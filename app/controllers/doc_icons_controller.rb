# encoding: utf-8
class  DocIconsController < ApplicationController
  def show
    @doc = DocumentBase.find params[:id]
    authorize! :access_doc_edit_screen, @doc

    render layout: nil
  end
end
