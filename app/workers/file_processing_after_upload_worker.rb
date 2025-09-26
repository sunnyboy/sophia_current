# encoding: utf-8
class FileProcessingAfterUploadWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :sophia_default

  def perform(doc_id, index = true)
    FileHandling::FileProcessingAfterUpload.new(doc_id, index).run!
  end
end
