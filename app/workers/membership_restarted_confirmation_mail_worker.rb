# encoding: utf-8
class MembershipRestartedConfirmationMailWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :emailing

  def perform(user_id, library_id)
    user    = User.find(user_id)
    library = Library.find(library_id)
    UserMailer.membership_restarted_confirmation(user, library).deliver
  end
end
