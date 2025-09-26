# encoding: utf-8
class MembershipDeletedConfirmationToLibraryAdminMailWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :emailing

  def perform(user_id, library_id, admin_id)
    user    = User.find(user_id)
    library = Library.find(library_id)
    admin   = User.find(admin_id)
    UserMailer.membership_deleted_confirmation_to_library_admin(user, library, admin).deliver
  end
end
