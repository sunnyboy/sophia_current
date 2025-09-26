# encoding: utf-8
class FoldersController < ApplicationController
  before_filter :authenticate_user_or_ad_hoc!
  before_filter :init

  def index
    @sqs_grid = initialize_grid(
      SavedQueryShare,
      conditions: [
        'saved_query_shares.user_id = ? and saved_queries.library_id = ?',
        @current_user_or_adhoc, @current_library.id
      ],
      order: 'saved_queries.name',
      include: { saved_query: :category_tags }
    )
  end

  protected

  def init
    @breadcrumb = ['folders.folders'._]
  end
end
