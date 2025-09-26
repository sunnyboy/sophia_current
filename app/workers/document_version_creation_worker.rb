# encoding: utf-8
class DocumentVersionCreationWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :emailing

  def perform(library_id, opts, file_content_id)
    DocumentFile.do_create_version(library_id, opts, file_content_id)
  end
end
