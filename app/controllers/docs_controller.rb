# encoding: utf-8
class DocsController < ApplicationController
  include CheckCurrentLibraryMixin
  include InitDocMixin
  include CommonRoutinesForDocListAndDocPicker

  before_filter :authenticate_user_or_ad_hoc!

  before_filter :check_current_library, only: :index

  before_filter :init_doc, only: [:destroy, :edit, :show]

  before_filter :cleanup_empty_payments_and_amounts, only: [:edit, :show]

  before_filter :init_query, only: :index

  DISPLAY_CONTENTS = true

  TAB_ATTRIBUTES   = '#tab-attributes'
  TAB_DETAILS      = '#tab-details'
  TAB_CONTENTS     = '#tab-contents'
  TAB_SHARING      = '#tab-sharing'
  TAB_NEW_VERSION  = '#tab-new-version'
  TAB_ADMIN        = '#tab-admin'

  def index
    if can?(:batch_share_docs, DocumentBase)
      @users_of_this_library = current_library_non_adhoc_users_without_current_user_and_the_given_users([@current_user_or_adhoc])
    end

    @tooltip_table = PageTagTooltipTableBuilder.build(params, @current_library)

    @saved_query = SavedQuery.new(name: flash[:erroneous_sq_name])

    grid_opts = {
      per_page:              DOCS_PER_PAGE,
      name:                  'docs',
      with_resultset:        :save_grid_state,
      include:               [:author, :recipients, :senders,
                              :projects, :category, :tags, :deletion_requests],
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

    if @sq && @sq.document_exceptions_present?
      grid_opts[:conditions][0] << ' and documents.id not in (?)'
      grid_opts[:conditions] << @sq.exception_document_ids
    end

    if @sq
      init_sq_sharing
    end

    # grid_opts[:conditions][0] << ' and projects.deleted_at is null'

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
  end

  def destroy
    # if @current_user_or_adhoc.is_admin_for?(@current_library)
    if can? :delete_doc_for_real, @doc
      @doc.destroy
      LogWorker.program @current_library, 'delete', subject: @current_user_or_adhoc, _object: @doc
    elsif can? :soft_delete_doc, @doc
      if share = @doc.shared_to?(@current_user_or_adhoc)
        share.destroy_and_add_share_specific_document_exception_for_if_share_caused_by_dynamic_sq_share!
      end
      DeletionRequest.create_explicit @doc, @current_user_or_adhoc

      LogWorker.program @current_library, 'soft_delete', subject: @current_user_or_adhoc, _object: @doc
    end

    comeback = params[:cb] || docs_path

    redirect_to comeback,
                notice: 'docs.deleted'._(n: @doc.name)
  end

  def new
    authorize! :upload_new_files, DocumentBase
  end

  def edit
    authorize! :access_doc_edit_screen, @doc

    @grid_state, @all_docs_in_grid_state_count, @previous_doc, @next_doc, @grid_state_position, @grid_state_id =
      init_grid_state @doc, params

    @next_previous_doc_link_method = :edit_doc_path

    LogWorker.program @current_library, 'visit_edit_page', subject: @current_user_or_adhoc, _object: @doc

    if @current_user_or_adhoc.is_admin_for?(@current_library)
      init_deletion_requests_grid
    end

    if @doc.library != @current_library
      redirect_to docs_path
      return
    end

    @shared_to_users =  @doc
                        .shared_to_users
                        .includes(:employments)
                        .where('employments.library_id = ?', @current_library.id)
        # where('shares.share_owner_id = ? and employments.library_id = ?', @current_user_or_adhoc, @current_library.id)

    # @users_of_this_library = @current_library.users.non_ad_hoc.where('users.id not in (?)', [@current_user_or_adhoc.id] + @shared_to_users.map(&:id))
    @users_of_this_library = current_library_non_adhoc_users_without_current_user_and_the_given_users @shared_to_users

    # '(not shares.implicit) and employments.library_id = ? and shares.document_id = ? and shares.share_owner_id = ?',

    @shared_to_users_grid = initialize_grid(Share,
      include: { user: :libraries },
      name: 'g2',
      order: 'shares.created_at',
      conditions: [
        '(not shares.implicit) and employments.library_id = ? and shares.document_id = ?',
        @current_library.id, @doc.id
      ]
    )

    if @doc.document_versions.count > 0
      @versions_grid = initialize_grid(DocumentVersion,
        name: 'g3',
        order: 'version',
        conditions: ['document_versions.document_id = ?', @doc.id]
      )
    end
  end

  def show
    authorize! :access_doc_view_screen, @doc

    @edit_link = true

    @grid_state, @all_docs_in_grid_state_count, @previous_doc, @next_doc, @grid_state_position, @grid_state_id =
        init_grid_state @doc, params

    @next_previous_doc_link_method = :doc_path

    if @doc.library != @current_library
      redirect_to docs_path
      return
    end

    LogWorker.program @current_library, 'visit_view_page', subject: @current_user_or_adhoc, _object: @doc
  end

  def uploaded
    redirect_to (params[:id] ? edit_doc_path(params[:id]) : docs_path), notice: 'docs.created'._
  end

  attr_reader :gs

  protected

  def init_sq_sharing
    @sq_shared_to_users =  @sq
                           .shared_to_users
                           .includes(:employments)
                           .where('employments.library_id = ?', @current_library.id)

    @potential_users_to_share_sq_to = current_library_non_adhoc_users_without_current_user_and_the_given_users @sq_shared_to_users

    @sq_shared_to_users_grid = initialize_grid(SavedQueryShare,
                                               include: { user: :libraries },
                                               name: 'g2',
                                               per_page: 5,
                                               order: 'saved_query_shares.created_at',
                                               conditions: [
                                                 '(not saved_query_shares.implicit) and employments.library_id = ? and saved_query_shares.saved_query_id = ?',
                                                 @current_library.id, @sq.id
                                               ]
    )
  end

  def init_deletion_requests_grid
    if can?(:manage, DeletionRequest)
      @del_grid = initialize_grid(DeletionRequest,
                                  name: 'del_grid',
                                  include: [:user, :document],
                                  conditions: ['documents.id = ?', @doc]
      )
    end
  end
end
