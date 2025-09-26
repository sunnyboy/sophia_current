# encoding: utf-8
class OtherLibraryUsersController < ApplicationController
  before_filter :authenticate_user!

  def index
    respond_to do |format|
      format.json do
        if (!params[:email].blank?) &&
           (user = User.find_by_email(params[:email].strip)) &&
           !user.is_employed_at?(@current_library) &&
           !user.ad_hoc
          render json: { name: user.name, email: user.email }
        else
          render json: false
        end
      end
    end
  end
end
