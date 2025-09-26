# encoding: utf-8
class  VersionUploadsController < ApplicationController
  before_filter :init_parent

  skip_before_filter :verify_authenticity_token

  def index
    redirect_to edit_doc_path(@doc, activate_tab: DocsController::TAB_NEW_VERSION, grid_state_id: params[:grid_state_id], gl: params[:gl]), notice: 'docs.version_uploaded'._
  end

  def create
    authorize! :upload_versions, DocumentBase

    uploaded_file = params[:file]

    filename     = uploaded_file.original_filename
    content_type = uploaded_file.content_type
    tempfile     = uploaded_file.tempfile

    @doc.replace_with(tempfile, filename, content_type)

    render json: { success: true }
  end

  protected

  def init_parent
    @doc = DocumentBase.find(params[:doc_id])
  end
end
