# encoding: utf-8
class DropboxManualImportsController < ApplicationController
  def show
    @import = DropboxManualImport.find(params[:id])

    authorize! :view_dropbox_import_progress, @import

    if @import.library != @current_library
      redirect_to docs_path
      return
    end

    @progress = @import.percentage_complete

    if @import.finished?

      downloaded_files = @import.download_state.downloaded

      flash[:notice] = if downloaded_files.size < 5
        'dropbox.imported'._(files: downloaded_files.to_sentence, count: downloaded_files.size)
      else
        'dropbox.imported_n_files'._(files_count: downloaded_files.size)
      end

      redirect_to docs_path

    end
  end
end
