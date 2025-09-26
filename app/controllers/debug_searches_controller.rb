# encoding: utf-8
class DebugSearchesController < ApplicationController
  include CheckCurrentLibraryMixin
  include InitDocMixin

  before_filter :authenticate_user_or_ad_hoc!

  before_filter :check_current_library

  def show
    if params[:id]
      doc = DocumentBase.find(params[:id])

      elastic_id = Elastic::Common.get_id(doc)
      idx = Elastic::Common.index_name(@current_library)

      url = "http://#{request.host}:9200/#{idx}/sophia_document/#{elastic_id}"
      redirect_to url

    end
  end
end
