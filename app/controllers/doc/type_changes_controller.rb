# encoding: utf-8
class  Doc::TypeChangesController < ApplicationController
  include InitDocMixin
  include CheckAccessForAjaxActionMixin
  include Doc::UpdateDocCategoryMixin

  before_filter :init_parent

  def update
    check_access_for_ajax_action(:assign_categories) do
      if update_doc_category(params[:categories_as_tags], @doc, @current_library)
        LogWorker.program @current_library, 'edit', subject: @current_user_or_adhoc, _object: @doc
      end

      render json: @doc.document_category_as_json_tag_list
    end
  end
end
