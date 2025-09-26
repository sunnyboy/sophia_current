# encoding: utf-8
class  RememberSelectedDocsController < ApplicationController
  before_filter :authenticate_user_or_ad_hoc!

  def create
    respond_to do |format|
      format.json do
        SelectedDocs.remember params[:ids], @current_user_or_adhoc.id
        render nothing: true
      end
    end
  end

  def destroy
    respond_to do |format|
      format.json do
        SelectedDocs.forget params[:ids], @current_user_or_adhoc.id
        render nothing: true
      end
    end
  end
end
