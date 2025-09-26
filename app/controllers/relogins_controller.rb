# encoding: utf-8
class ReloginsController < ApplicationController
  include ContextSwitchMixin

  before_filter :authenticate_user!

  def update
    authorize! :sign_in_as, @current_library

    if user = User.where(id: params[:id]).first
      remove_library_context
      sign_in :user, user
      redirect_to after_sign_in_path_for(user)
    else
      redirect_to :back

    end
  end
end
