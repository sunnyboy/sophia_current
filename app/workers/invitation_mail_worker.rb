# encoding: utf-8
class InvitationMailWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :emailing

  def perform(invitation_id, library_id)
    invitation = Invitation.find(invitation_id)
    library    =    Library.find(library_id)

    UserMailer.invitation_email(invitation, library).deliver
  end
end
