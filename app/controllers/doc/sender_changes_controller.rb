# encoding: utf-8
class  Doc::SenderChangesController < ApplicationController
  include InitDocMixin
  include CheckAccessForAjaxActionMixin
  include Doc::SenderOrRecipientChangesMixin

  before_filter :init_parent

  def update
    update_recipients_or_senders :senders_as_tags, :set_senders, :document_senders_as_json_tag_list
  end
end
