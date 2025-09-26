# encoding: utf-8
class LinkedToLibraryAndDocumentSharedConfirmationMailWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :emailing

  def perform(library_id, sharer_id, share_to_user_id, doc_id, message = nil)
    library       = Library.find(library_id)
    sharer        = User.find(sharer_id)
    share_to_user = User.find(share_to_user_id)
    doc           = DocumentBase.find(doc_id)
    UserMailer.linked_to_library_and_document_shared_confirmation(library, sharer, share_to_user, doc, message).deliver
  end
end
