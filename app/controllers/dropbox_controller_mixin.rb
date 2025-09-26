# encoding: utf-8
module DropboxControllerMixin
  # Move other methods here from DropboxAutoImportConfigurationsController ???

  def get_dropbox_account
    DropboxAccount.for_user(@current_user)
  end
end
