# encoding: utf-8
class RegistrationsController < Devise::RegistrationsController
  include AdHocAccessCheckMixin

  def create
    super.tap do
      kill_ah_session
    end
  end

  def after_inactive_sign_up_path_for(_user)
    '/confirmation_notification'
  end

  # DO NOT REMOVE!
  # THIS IS A VERSION WITH CAPTCHA
  # def create
  #   if session[:invitation] || verify_recaptcha
  #     super.tap do
  #       kill_ah_session
  #     end
  #   else
  #     build_resource
  #     flash.now[:alert] = 'registration.captcha_error'._

  #     clean_up_passwords resource
  #     render 'new'
  #   end
  # end
end
