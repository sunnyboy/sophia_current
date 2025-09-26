# encoding: utf-8
class GridStatesController < ApplicationController
  before_filter :init_object
  before_filter :authenticate_user_or_ad_hoc!

  def show
    respond_to do |format|
      format.json do
        last_viewed_doc_id = if @gs
          @gs.last_viewed_document_id
        end

        render json: last_viewed_doc_id
      end
    end
  end

  def update
    respond_to do |format|
      format.json do
        doc = DocumentBase.where(id: params[:doc_id]).first
        @gs.remember_last_viewed_document!(doc)

        render nothing: true
      end
    end
  end

  protected

  def init_object
    @gs = GridState.where(id: params[:id]).find(:first)
  end
end
