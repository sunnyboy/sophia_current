# encoding: utf-8
class CreateDropboxLibraryFoldersWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :sophia_default

  def perform(dropbox_account_id)
    if (dropbox_account = DropboxAccount.where(id: dropbox_account_id).find(:first)) &&
       dropbox_account.configured? && dropbox_account.verify_access

      Dropbox::Operations.create_missing_library_directories(dropbox_account)

    end
  end
end
