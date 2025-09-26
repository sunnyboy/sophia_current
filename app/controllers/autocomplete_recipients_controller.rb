# encoding: utf-8
class AutocompleteRecipientsController < ApplicationController
  before_filter :authenticate_user!

  include AutocompletionMixin

  def index
    sender_or_recipient_autocompletion :recipients
  end
end
