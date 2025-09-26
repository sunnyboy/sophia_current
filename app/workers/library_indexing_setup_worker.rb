# encoding: utf-8
class LibraryIndexingSetupWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :emailing

  def perform(library_id)
    if library = Library.where(id: library_id).first
      Elastic::Common.setup_library_indexing library
    end
  end
end
