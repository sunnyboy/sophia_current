# encoding: utf-8
class  Doc::FilledFlagsController < ApplicationController
  include InitDocMixin

  before_filter :init_parent

  def show
    respond_to do |format|
      format.json do
        render json: DocumentFile::FILLED[@doc.filled]
      end
    end
  end
end
