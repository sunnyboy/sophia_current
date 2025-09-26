# encoding: utf-8
class DocBulkIgnoresController < ApplicationController
  include DocBulkDeletionsMixin

  before_filter :authenticate_user_or_ad_hoc!

  def destroy
    if can?(:manage, DeletionRequest)
      doc_ids = []
      total_deletion_request_count = 0
      process_docs_for_deletion(:ignore) do |doc, _counter_closure|
        deletion_requests_count = doc.deletion_requests.count
        if deletion_requests_count > 0
          doc_ids << doc
          total_deletion_request_count += deletion_requests_count
        end
      end

      unless doc_ids.empty?
        DeletionRequest.bulk_delete_deletion_requests doc_ids

        flash[:notice] = 'docs.deletion_requests_for_documents_deleted'._(count: total_deletion_request_count)
      end
    end

    redirect_to :back
  end
end
