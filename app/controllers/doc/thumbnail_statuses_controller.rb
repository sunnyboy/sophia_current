# encoding: utf-8
class  Doc::ThumbnailStatusesController < ApplicationController
  include InitDocMixin

  before_filter :init_parent

  def show
    authorize! :access_doc_edit_screen, @doc

    respond_to do |format|
      format.html do
        @format = params[:id].intern
        @link_to = params[:link_to]
        render layout: false, file: 'docs/thumbnail'
      end

      format.json do
        response = false

        if params[:id] && @doc.has_thumbnail?(params[:id].intern)
          response = true
        end

        render json: response
      end
    end
  end
end
