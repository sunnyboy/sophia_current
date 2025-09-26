# encoding: utf-8
class  UploadsController < ApplicationController
  before_filter :init_parent

  skip_before_filter :verify_authenticity_token

  def index
    render nothing: true
  end

  def create
    authorize! :upload_new_files, DocumentBase

    uploaded_file = params[:file]

    filename     = uploaded_file.original_filename
    content_type = uploaded_file.content_type
    tempfile     = uploaded_file.tempfile

    doc = DocumentFile.create_from_tempfile(
      filename,
      tempfile,
      content_type,
      @current_library,
      @current_user_or_adhoc
    )

    unless FileHandling::FileProcessingAfterUpload.async
      doc.reload # the thumbnail status might have changed in FileProcessingAfterUpload and we need to reload the doc
    end

    render json: { url: edit_doc_path(doc) }
  end

  protected

  def init_parent
    @library = Library.find(params[:library_id])
  end
end
