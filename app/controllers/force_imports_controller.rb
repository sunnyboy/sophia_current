# encoding: utf-8
class ForceImportsController < ApplicationController
  before_filter :authenticate_user!

  include DropboxControllerMixin

  def create
    @dropbox_account = get_dropbox_account

    if @dropbox_account.configured? && @dropbox_account.account_info
      ImportDropboxFilesWorker.perform_async(@dropbox_account.id)

      flash[:notice] = 'dropbox_auto_import_configurations.will_be_executed'._

    else

      flash[:alert] = 'dropbox_auto_import_configurations.will_not_be_executed_because_not_configured'._

    end

    redirect_to :back
  end
end
