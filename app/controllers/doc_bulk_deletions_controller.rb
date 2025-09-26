# encoding: utf-8
class DocBulkDeletionsController < ApplicationController
  include DocBulkDeletionsMixin

  before_filter :authenticate_user_or_ad_hoc!

  def destroy
    process_docs_for_deletion do |doc, counter_closure|
      if can? :delete_doc_for_real, doc
        doc.destroy
        counter_closure.call
      elsif can? :soft_delete_doc, doc
        if share = doc.shared_to?(@current_user_or_adhoc)

          share.destroy_and_add_share_specific_document_exception_for_if_share_caused_by_dynamic_sq_share!
          counter_closure.call

        end

        DeletionRequest.create_explicit doc, @current_user_or_adhoc

      end
    end

    redirect_to :back
  end
end
