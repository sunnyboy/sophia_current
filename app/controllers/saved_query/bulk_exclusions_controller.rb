# encoding: utf-8
class SavedQuery::BulkExclusionsController < ApplicationController
  include DocBulkDeletionsMixin

  before_filter :authenticate_user!

  def destroy
    if share = @current_user.saved_query_shares.includes(:saved_query)
               .where(['saved_queries.library_id = ? and saved_query_shares.saved_query_id = ?', @current_library.id, params[:saved_query_id]])
               .find(:first)

      sq = share.saved_query

      process_docs_for_deletion('saved_queries.excluded_n_docs') do |doc, counter_closure|
        sq.add_global_document_exception_for(doc)

        counter_closure.call
      end
    end

    redirect_to :back
  end
end
