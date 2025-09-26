# encoding: utf-8
class  Doc::RecipientChangesController < ApplicationController
  include InitDocMixin
  include CheckAccessForAjaxActionMixin
  include Doc::SenderOrRecipientChangesMixin

  before_filter :init_parent

  def update
    update_recipients_or_senders :recipients_as_tags, :set_recipients, :document_recipients_as_json_tag_list
  end
end
