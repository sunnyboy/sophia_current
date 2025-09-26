# encoding: utf-8
class LibraryIndexRemovalWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :emailing

  def perform(library_id)
    Elastic::DocumentIndexer.new.remove_index_for_library(library_id)
  end
end
