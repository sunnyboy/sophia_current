# encoding: utf-8
class LinkedToLibraryConfirmationMailWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :emailing

  def perform(invitation_id, library_id)
    invitation = Invitation.find(invitation_id)
    library    = Library.find(library_id)
    UserMailer.linked_to_library_confirmation(invitation, library).deliver
  end
end
