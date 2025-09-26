# encoding: utf-8
class SearchesController < ApplicationController
  include CheckCurrentLibraryMixin
  include InitDocMixin

  before_filter :authenticate_user_or_ad_hoc!

  before_filter :check_current_library

  def show
    if params[:q]

      @can_view_versions = can?(:upload_versions, DocumentBase)

      @hcc_decorator =
        LoadHideColumnConfigurationTools.load_hide_column_configuration_for_user_and_its_decorator(
          @current_user_or_adhoc, @current_library, params)

      searcher = Elastic::DocumentSearcher.new(
        @current_library,
        params[:q],
        @current_user_or_adhoc,
        @can_view_versions,
        can?(:view_all_library_docs_even_not_shared, DocumentBase)
      )

      offset = params[:o].to_i if params[:o].is_a?(String)

      offset = 0 if offset.blank?

      begin
        @new_offset, @results = searcher.search(offset: offset)
      rescue
        @elastic_down = true
      end

      respond_to do |format|
        format.json do
          html = render_to_string partial: 'searches/results', formats: [:html]
          render json: {
            contents: html,
            next_offset: @new_offset
          }
        end

        format.html do
          render
        end
      end

    end
  end
end
