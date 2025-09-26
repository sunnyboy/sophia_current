# encoding: utf-8
class HideColumnConfigurationsController < ApplicationController
  def create # only for user scopes
    if params[:hcc]
      hcc = LoadHideColumnConfigurationTools.new_hcc(@current_user_or_adhoc, @current_library)

      hcc.set! params[:hcc]

    end

    redirect_to :back
  end

  def update
    if params[:id] && hcc = HideColumnConfiguration.find(params[:id])

      authorize! :edit, hcc

      hcc.set! params[:hcc]
    end
    redirect_to :back
  end
end
