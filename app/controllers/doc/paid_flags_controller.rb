# encoding: utf-8
class  Doc::PaidFlagsController < ApplicationController
  include InitDocMixin

  before_filter :init_parent

  def show
    respond_to do |format|
      format.json do
        render json: DocumentFile::PAID[@doc.paid]
      end
    end
  end
end
