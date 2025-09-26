# encoding: utf-8
class LibraryRemovalWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :emailing

  def perform(library_id)
    library = Library.find(library_id)

    library.destroy_all_saved_queries!

    library.destroy_all_employments!

    library.destroy_all_paranoid_data!

    library.destroy

    library.admins.each do |admin|
      MembershipDeletedConfirmationToLibraryAdminMailWorker.perform_async(current_user.id, library.id, admin.id)
    end
  end
end
