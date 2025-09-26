# encoding: utf-8
class  Doc::LinkCommentsController < ApplicationController
  include InitDocMixin

  before_filter :init_parent

  def index
    authorize! :access_doc_edit_screen, @doc

    respond_to do |format|
      format.json do
        comments = DocumentLink
                   .includes(:source_document)
                   .where('document_links.comment like ?', '%' + params[:term] + '%')
                   .where(documents: { library_id: @current_library.id })
                   .order('comment asc')
                   .pluck(:comment)
                   .uniq

        render json: comments
      end
    end
  end
end
