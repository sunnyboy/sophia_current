# encoding: utf-8
class FileCleanupOnDeletionWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :sophia_default

  def perform(all_remote_paths_to_destroy, doc_id, library_id, version, async = true)
    FileCleanupOnDeletion.clean(all_remote_paths_to_destroy, doc_id, library_id, version, async)
  end
end
