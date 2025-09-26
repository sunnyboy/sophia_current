# encoding: utf-8
module CommonRoutinesForDocListAndDocPicker
  protected

  def init_grid_state(doc, _params)
    if !_params[:grid_state_id].blank? && gs = GridState.enter_navigation(_params[:grid_state_id])

      all_docs_in_grid_state_count = gs.count

      if grid_state_position = gs.position_of(doc)

        previous_doc = gs.previous_doc doc, grid_state_position
        next_doc     = gs.next_doc doc, grid_state_position

        # human, 1-based
        grid_state_position = grid_state_position + 1

        grid_state_id = _params[:grid_state_id]

        gs.remember_last_viewed_document!(doc)

        [gs, all_docs_in_grid_state_count, previous_doc, next_doc, grid_state_position, grid_state_id]
      else
        [nil] * 6
      end

    else
      [nil] * 6
    end
  end

  def save_grid_state(_active_relation)
    call_parameters = GridState::WiceGridSqlCallParameters.new(@docs_grid.ar_options)

    if @initial_doc_order_on
      call_parameters.order = DocumentBase::INITIAL_DOC_ORDER
    end

    @gs = GridState.hit(@current_employment, request.original_fullpath, call_parameters)
  end

  def init_query
    query_id = params[:strict_query_id] || params[:free_query_id]
    if query_id

      share = @current_user_or_adhoc.saved_query_shares.includes(:saved_query).find_by_saved_query_id(query_id)

      # if (sq = @current_user_or_adhoc.shared_saved_queries.find_by_id(query_id)) && sq.library == @current_library
      if (share = @current_user_or_adhoc.saved_query_shares.includes(:saved_query).find_by_saved_query_id(query_id)) &&
         (sq = share.saved_query) &&
         sq.library == @current_library

        @strict_mode = params[:strict_query_id]
        @free_mode = ! @strict_mode

        if !params[:v].blank? && params[:v].to_i != sq.version
          flash[:notice] = 'saved_queries.saved_query_updated_in_page'._

          url_helper = @free_mode ? :free_query_docs_path : :strict_query_docs_path

          redirect_to(send(url_helper, sq, sq.to_params))
          return false
        end

        share.touch

        if sq.count && sq.count > 200
          SqBindWorker.perform_async(sq.id)
        else
          sq.bind!(async_dynamic_shares: true)
        end

        @sq_mode = true

        @breadcrumb = if @doc
          [['docs.picking_docs_for'._(doc: @doc.name), doc_picking_docs_path(@doc)], 'saved_queries.query_n'._(name: sq.name)]
        else
          [['docs.docs'._, docs_path], 'saved_queries.query_n'._(name: sq.name)]
        end

        @sq = sq.decorate
        @share = share

      else
        redirect_to docs_path
        false
      end
    else
      @breadcrumb = if @doc
        @breadcrumb = ['docs.picking_docs_for'._(doc: @doc.name)]
      else
        @breadcrumb = ['docs.docs'._]
      end
    end
  end

  def init_sq_lists
    @last_used_sqs = @current_user_or_adhoc.saved_query_shares_with_loaded_saved_queries
                     .where(['saved_queries.library_id = ?', @current_library.id])
                     .ordered_by_last_accessed_at.limit(10)

    @all_sqs = @current_user_or_adhoc.saved_query_shares_with_loaded_saved_queries
               .where(['saved_queries.library_id = ?', @current_library.id])
               .order('saved_queries.name')

    @quick_access_sqs = @current_user_or_adhoc.quick_access_saved_query_shares_with_loaded_saved_queries
                        .where(['saved_queries.library_id = ?', @current_library.id])
  end
end
