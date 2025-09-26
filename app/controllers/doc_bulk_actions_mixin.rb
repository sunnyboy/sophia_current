# encoding: utf-8
module DocBulkActionsMixin
  def bulk_action
    if params[:selected_ids]
      selected_ids = JSON.parse params[:selected_ids]

      docs = DocumentBase
             .where(
               'documents.id in (?) and documents.library_id = ?',
               selected_ids, @current_library).all

      yield docs

    end
  end
end
