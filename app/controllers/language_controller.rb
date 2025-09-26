# encoding: utf-8
class LanguageController < ActionController::Base
  def update
    if params[:lang]
      session[:lang] = params[:lang]
      I18n.locale = session[:lang]

      if current_user && current_user.language != session[:lang]
        current_user.language = session[:lang]
        current_user.save
      end

    end

    redirect_to :back
  end
end
