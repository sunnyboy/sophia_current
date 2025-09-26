# encoding: utf-8
class DropboxUploadsController < ApplicationController
  before_filter :init_parent

  skip_before_filter :verify_authenticity_token

  def create
    authorize! :upload_new_files, DocumentBase

    import = nil

    if params[:submitted_files]
      struct = JSON.parse params[:submitted_files]

      import = DropboxManualImport.plan struct, @current_library.id, @current_user_or_adhoc.id

      if import == :empty_files
        redirect_to :back, alert: 'dropbox_manual_imports.zero_byte_files'._
        return
      end

    end

    redirect_to(import ? dropbox_manual_import_path(import) : docs_path)
  end

  protected

  def init_parent
    @library = Library.find(params[:library_id])
  end
end
