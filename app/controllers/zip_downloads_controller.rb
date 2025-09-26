# encoding: utf-8
class ZipDownloadsController < ApplicationController
  def show
    if zip_request = ZipRequest.where(id: params[:id], ids_hash: params[:ids_hash]).first

      remote_file_storage = FileHandling::RemoteFileStorage.new
      url = remote_file_storage.url_for_path(zip_request.remote_zip_path)

      zip_request.update_last_downloaded_at
      LogWorker.program @current_library, 'download_zip', _object: zip_request, subject: @current_user_or_adhoc

      if params[:r]
        redirect_to url
      else
        flash[:notice] = 'zip_requests.downloading'._
        @redirect_to = url
        render template: 'home/index'
      end
    else
      redirect_to root_path, notice: 'zip_requests.not_found'._
    end
  end
end
