# encoding: utf-8
class ImportDropboxFileDeletionWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :sophia_default

  def perform(dropbox_account_id, path)
    if (dropbox_account = DropboxAccount.where(id: dropbox_account_id).find(:first)) &&
       dropbox_account.configured? && dropbox_account.verify_access

      Dropbox::Operations.delete_file(dropbox_account, path)

    end
  end
end
