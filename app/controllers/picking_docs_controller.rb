# encoding: utf-8
class PickingDocsController < ApplicationController
  include CheckCurrentLibraryMixin
  include CommonRoutinesForDocListAndDocPicker

  before_filter :authenticate_user_or_ad_hoc!

  before_filter :check_current_library

  before_filter :init_doc

  before_filter :init_query
  before_filter :init_sq_lists

  # http://localhost:3000/docs/479/strict_queries/3/picking_docs
  # http://localhost:3000/docs/479/picking_docs
  # doc_strict_query_picking_docs(query)

  def index
    @grid_state, @all_docs_in_grid_state_count, @previous_doc, @next_doc, @grid_state_position, @grid_state_id =
      init_grid_state @doc, params

    @tooltip_table = PageTagTooltipTableBuilder.build(params, @current_library)

    @saved_query = SavedQuery.new(name: flash[:erroneous_sq_name])

    grid_opts = {
      per_page:              DOCS_PER_PAGE,
      name:                  'docs',
      with_resultset:        :save_grid_state,
      include:               [:author, :recipients, :senders, :projects, :category, :tags],
      enable_export_to_csv:  true,
      csv_field_separator:   ',',
      csv_file_name:         'docs.docs'._
    }

    if can? :view_all_library_docs_even_not_shared, DocumentBase
      grid_opts[:conditions] = ['documents.library_id = ?', @current_library.id]
    else
      grid_opts[:include] << :shares
      grid_opts[:conditions] = [
        # you can see your own docs always
        # but you cannot see shared docs if they are private
        '(shares.implicit is true or documents.public is true) and ' \
        'documents.library_id = ? and shares.user_id = ? ',
        @current_library.id, @current_user_or_adhoc.id
      ]
    end

    if @strict_mode
      # p @sq.document_ids
      grid_opts[:conditions][0] << ' and documents.id in (?)'
      grid_opts[:conditions] << @sq.document_ids
    end

    exclude_exceptions_and_linked_documents(grid_opts)

    klass_or_scope = if params.key?(:docs) && params[:docs].key?(:order)
      DocumentBase
    else
      @initial_doc_order_on = true
      DocumentBase.initial_doc_order
    end

    @docs_grid = initialize_grid(klass_or_scope, grid_opts)

    init_sq_lists

    @hcc, @hcc_decorator =
      LoadHideColumnConfigurationTools.load_hide_column_configuration(
        @current_user_or_adhoc,
        @current_library,
        params,
        @sq.try(:source)
      )

    export_grid_if_requested('docs' => 'grid')

    render layout: 'application_no_nav'
  end

  protected

  def exclude_exceptions_and_linked_documents(grid_opts)
    ids_to_exclude = [@doc.id] + @linked_documents.map(&:id)

    if @sq && @sq.document_exceptions_present?
      ids_to_exclude += @sq.exception_document_ids
    end

    grid_opts[:conditions][0] << ' and documents.id not in (?)'
    grid_opts[:conditions] << ids_to_exclude
  end

  def init_doc
    @doc = DocumentBase.find(params[:doc_id])
    @linked_documents = @doc.all_linked_documents
  end
end
