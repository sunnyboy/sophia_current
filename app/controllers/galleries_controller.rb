# encoding: utf-8
class GalleriesController < ApplicationController
  include CheckCurrentLibraryMixin

  before_filter :authenticate_user_or_ad_hoc!
  before_filter :check_current_library

  def index
    if params[:grid_state_id]
      redirect_to gallery_path(params[:grid_state_id], page: params[:page])
    else
      redirect_to :back
    end
  end

  class DocsPaginator
    attr_reader :current_page

    def initialize(doc_ids, current_page)
      current_page = 1 if current_page.blank?
      @doc_ids, @current_page = doc_ids, current_page.to_i
    end

    def ids_for_page
      from = DOCS_PER_PAGE * (current_page - 1)
      to = from + DOCS_PER_PAGE - 1
      @doc_ids[from..to]
    end

    def limit_value
      1
    end

    def total_pages
      pages, remainder = @doc_ids.size.divmod(DOCS_PER_PAGE)
      remainder == 0 ? pages : pages + 1
    end
  end

  def show
    @grid_state = GridState.enter_navigation(params[:id])

    if @grid_state.employment.library != @current_library
      redirect_to docs_path
      return
    end

    @dp = DocsPaginator.new(@grid_state.ids, params[:page])

    ids = @dp.ids_for_page
    @docs = DocumentBase.find(ids, order: "field(id, #{ids.join(',')})")

    @breadcrumb = [['docs.docs'._, docs_path], 'docs.gallery'._]
  end
end
