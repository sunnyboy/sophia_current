# encoding: utf-8
class LogoutsController < ApplicationController
  before_filter :authenticate_user!

  def destroy
    current_user.last_page_before_sign_out = request.env['HTTP_REFERER']
    current_user.last_library = @current_library ? @current_library : nil
    current_user.save!
    redirect_to destroy_user_session_path
  end
end
