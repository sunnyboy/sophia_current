# encoding: utf-8
class DocumentVersionIndexerWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :emailing

  def perform(doc_id)
    if doc = DocumentBase.where(id: doc_id).first

      indexer = Elastic::DocumentIndexer.new

      doc.document_versions.each do |version|
        indexer.index(
          version,
          version.file_paths_for_master_file_in_local_file_cache.full_absolute_path,
          doc.library.id
        )
      end
    end
  end
end
