# encoding: utf-8
class S3FileCleanupWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :sophia_default

  def perform(filename)
    file_storage = FileHandling::RemoteFileStorage.new

    file_storage.delete_by_path filename
  end
end
