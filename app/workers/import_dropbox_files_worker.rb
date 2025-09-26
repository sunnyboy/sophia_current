# encoding: utf-8
class ImportDropboxFilesWorker
  include Sidekiq::Worker

  sidekiq_options retry: 0, queue: :sophia_default

  def perform(dropbox_account_id)
    if (dropbox_account = DropboxAccount.where(id: dropbox_account_id).find(:first)) &&
       dropbox_account.configured? && dropbox_account.verify_access

      user = dropbox_account.user

      import = DropboxAutoImport.new(dropbox_account: dropbox_account)
      saved = false

      SemaphorBlock.run_exclusively_for("dropbox_importing_#{dropbox_account.id}") do
        Dropbox::Operations.download_each_source_file(dropbox_account) do |filename, path, tempfile, library|
          unless saved
            import.save
            saved = true
          end

          doc = DocumentFile.create_from_tempfile(
            filename,
            tempfile,
            'unknown',
            library,
            user
          )

          DropboxAutoImportedFile.create(
            dropbox_auto_import: import,
            library:             library,
            document:            doc,
            name:                filename,
            path:                path
          )

          ImportDropboxFileDeletionWorker.perform_async(dropbox_account_id, path)
        end
      end

    end
  end
end
