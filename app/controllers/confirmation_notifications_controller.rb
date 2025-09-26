# encoding: utf-8
class ConfirmationNotificationsController < ApplicationController
  def show
    flash.now[:notice] = nil
  end
end
