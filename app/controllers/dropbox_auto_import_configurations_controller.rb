# encoding: utf-8
class DropboxAutoImportConfigurationsController < ApplicationController
  include DropboxControllerMixin

  before_filter :authenticate_user!

  def index
    @dropbox_account = get_dropbox_account

    if params[:code]
      flow = get_flow
      access_token, dropbox_user_id = flow.finish(params)

      if (another_account = DropboxAccount.account_for_dropbox_user(dropbox_user_id)) && another_account.user && another_account.user != @current_user
        redirect_to dropbox_auto_import_configurations_path, alert: 'dropbox_auto_import_configurations.already_used_by_user'._(another_user_email: another_account.user.email, another_user_name: another_account.user.name)
      else
        @dropbox_account.configure!(access_token, dropbox_user_id)
        ImportDropboxFilesWorker.perform_async(@dropbox_account.id)
        redirect_to dropbox_auto_import_configurations_path, notice: 'dropbox_auto_import_configurations.authorized'._
      end
    elsif params[:error]
      redirect_to dropbox_auto_import_configurations_path, alert: 'dropbox_auto_import_configurations.authorization_failed'._
    end

    if @dropbox_account.configured?

      if @dropbox_account_info = @dropbox_account.account_info
        @configured = true
        init_imported_files_grid
      else
        @access_was_revoked = true
      end
    else

      @url_for_authorization = url_for_authorization

    end
  end

  def edit
  end

  def update
  end

  private

  def init_imported_files_grid
    @libraries_select = @current_user.libraries.map { |l| [l.name, l.id] }

    @imported_files_grid = initialize_grid(DropboxAutoImportedFile,
                                           include:         [:library, :document, { dropbox_auto_import: { dropbox_account: :user } }],
                                           name:            'g',
                                           order:           'dropbox_auto_imported_files.created_at',
                                           order_direction: 'desc',
                                           conditions:  ['users.id = ?', @current_user.id]
    )
  end

  def get_flow
    protocol = Rails.env.production? ? 'https' : 'http'

    DropboxOAuth2Flow.new(DROPBOX_APP_KEY, DROPBOX_APP_SECRET,
                          dropbox_auto_import_configurations_url(protocol: protocol),
                          session, :dropbox_auth_csrf_token)
  end

  def url_for_authorization
    get_flow.start
  end
end
