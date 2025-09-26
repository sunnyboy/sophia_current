# encoding: utf-8
class ZipUploadAndNotifyWorker
  include Sidekiq::Worker

  sidekiq_options retry: 0, queue: :zipping

  def perform(zip_request_id)
    ZipRequest.zip_upload_and_notify zip_request_id
  end
end
