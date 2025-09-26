# encoding: utf-8
class SavedQueriesController < ApplicationController
  include CheckCurrentLibraryMixin

  before_filter :authenticate_user_or_ad_hoc!

  before_filter :check_current_library

  TAB_SQ       = '#tab-sq'
  TAB_SHARING  = '#tab-sharing'

  TAB_LAST_VIEWED = '#tab_last_viewed'
  TAB_QUICK_ACCESS = '#tab_quick_access'

  def index
    respond_to do |format|
      format.json do
        if params[:val].blank? ||
           params[:library_id].blank? ||
           (current_library = Library.where(id: params[:library_id]).find(:first)).blank?
          render(json: true)
          return
        end

        render json: !current_library.saved_queries.where(name: params[:val]).find(:first)
      end
    end
  end

  def show
    sq = SavedQuery.find(params[:id])

    if can?(:access_saved_query, sq)
      @current_employment.update_qa_visibility! false
      LoadHideColumnConfigurationTools.reset_sq_share_visibility_to_sq_visibility!(sq, @current_user_or_adhoc)

      get_back_to = if params[:doc_id]
        doc_strict_query_picking_docs_path(params[:doc_id], sq, sq.to_params)
      else
        strict_query_docs_path(sq, sq.to_params)
      end

      redirect_to get_back_to
    else
      redirect_to :back
    end
  end

  def destroy
    if (sq = SavedQuery.find_by_id(params[:id])) && (sq.library == @current_library)
      if can?(:delete_saved_query, sq)
        sq.destroy_and_revoke_all_shares!
        flash[:notice] = 'saved_queries.destroyed'._(name: sq.name)
      else
        SavedQueryShare.revoke(@current_user_or_adhoc, sq)
        flash[:notice] = 'saved_queries.destroyed'._(name: sq.name)
      end
      LogWorker.program @current_library, 'destroy', subject: @current_user_or_adhoc, _object: sq
    end

    come_back = if params[:cat]
      folders_path
    else
      docs_path
    end

    redirect_to come_back
  end

  def update
    if params[:docs].blank? || params[:docs][:f].blank?
      redirect_to :back, alert: 'saved_queries.nothing_to_save'._
      return
    end

    sq = @current_user_or_adhoc.own_queries.find(params[:id])

    if can?(:modify_saved_query, sq)

      sq.update! params[:docs][:f]

      sq.bind!(async_dynamic_shares: true)

      LogWorker.program @current_library, 'update', subject: @current_user_or_adhoc, _object: sq
      flash[:notice] = 'saved_queries.updated'._(query: sq.name)

    end

    redirect_to free_query_docs_path(sq, sq.to_params)
  end

  def create
    authorize! :create_saved_query, SavedQuery

    unless params[:saved_query] && (sq_name = params[:saved_query][:name]) && !sq_name.blank?
      redirect_to :back, alert: 'saved_queries.no_name_for_sq'._
      return
    end

    if params[:docs].blank? || params[:docs][:f].blank?
      redirect_to :back, alert: 'saved_queries.nothing_to_save'._
      return
    end

    if max = @current_user_or_adhoc.maximum_number_of_own_saved_queries_for_library_reached?(@current_library)
      redirect_to :back, alert: 'saved_queries.maximum_number_of_own_saved_queries_for_library_reached'._(n: max)
      return
    end

    sq = SavedQuery.build(sq_name, params[:docs][:f], @current_library, @current_user_or_adhoc)

    if sq.new_record?

      if sq.errors && sq.errors.include?(:name)
        flash[:erroneous_sq_name] = sq.name
        flash[:alert] = 'saved_queries.name_taken'._(sq: sq.name, library: @current_library.name)
      end

      redirect_to :back
    else

      sq.bind!(async_dynamic_shares: true)

      LogWorker.program @current_library, 'create', subject: @current_user_or_adhoc, _object: sq
      redirect_to strict_query_docs_path(sq, sq.to_params), notice: 'saved_queries.saved'._(query: sq_name)

    end
  end
end
