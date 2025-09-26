# encoding: utf-8
class  Doc::DownloadsController < ApplicationController
  include InitDocMixin
  include AdHocAccessCheckMixin

  before_filter :init_parent

  def show
    if @current_user_or_adhoc
      authorize! :download, @doc

      if_file_uploaded_to_s3? do
        redirect_to url_to_doc
      end

    else

      if params[:code] && @doc.secret_access_code_ok?(params[:code])

        if_file_uploaded_to_s3? do
          redirect_to url_to_doc
        end

      else
        redirect_to docs_path, alert: 'ad_hoc_shares.no_access'._
      end
    end
  end

  private

  def if_file_uploaded_to_s3?
    if @doc.main_file_already_uploaded?
      yield
    else
      redirect_to edit_doc_path(@doc), notice: 'docs.not_yet_on_remote_storage'._
    end
  end

  def url_to_doc
    if params[:version] && (version = @doc.document_versions.find_by_version(params[:version]))

      LogWorker.program @current_library, 'version_download', subject: @current_user_or_adhoc, _object: version if @current_user_or_adhoc

      version.force_download_url
    else

      LogWorker.program @current_library, 'download', subject: @current_user_or_adhoc,  _object: @doc if @current_user_or_adhoc

      @doc.force_download_url
    end
  end
end
