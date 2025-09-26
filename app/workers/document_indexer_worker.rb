# encoding: utf-8
class DocumentIndexerWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :emailing

  def perform(doc_id, filepath = nil, library_id = nil)
    if doc = DocumentBase.where(id: doc_id).first
      Elastic::DocumentIndexer.new.index(doc, filepath, library_id)
    end
  end
end
