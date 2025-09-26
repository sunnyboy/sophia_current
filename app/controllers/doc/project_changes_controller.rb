# encoding: utf-8
class  Doc::ProjectChangesController < ApplicationController
  include InitDocMixin
  include CheckAccessForAjaxActionMixin
  include Doc::UpdateDocProjectsMixin

  before_filter :init_parent

  def update
    check_access_for_ajax_action(:assign_projects) do
      if update_projects(@doc, params[:projects_as_tags], @current_library)
        LogWorker.program @current_library, 'edit', subject: @current_user_or_adhoc, _object: @doc
      end

      @doc.calculate_filled_not_filled_and_save

      render json: @doc.document_projects_as_json_tag_list
    end
  end
end
