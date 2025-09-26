# encoding: utf-8
class ZipDownloadWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :sophia_default

  def perform(zip_request_download_file_id)
    ZipRequestDownloadFile.download zip_request_download_file_id
  end
end
