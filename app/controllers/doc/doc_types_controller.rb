# encoding: utf-8
class Doc::DocTypesController < ApplicationController
  include InitDocMixin

  before_filter :init_parent

  def show
    respond_to do |format|
      format.json do
        render json: { doc_type: @doc.source.class.to_s }
      end
    end
  end
end
