# encoding: utf-8
class AutocompleteSendersController < ApplicationController
  before_filter :authenticate_user!

  include AutocompletionMixin

  def index
    sender_or_recipient_autocompletion :senders
  end
end
