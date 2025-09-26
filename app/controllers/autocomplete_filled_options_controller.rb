# encoding: utf-8
class AutocompleteFilledOptionsController < ApplicationController
  before_filter :authenticate_user!

  include AutocompletionForPredefinedValuesMixin

  def index
    render json: filter_predefined_values(DocumentDecorator.localized_filled_custom_autocompletion)
  end
end
