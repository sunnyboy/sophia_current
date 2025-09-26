# encoding: utf-8
class MembershipPausedConfirmationMailWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :emailing

  def perform(user_id, library_id)
    user    = User.find(user_id)
    library = Library.find(library_id)
    UserMailer.membership_paused_confirmation(user, library).deliver
  end
end
