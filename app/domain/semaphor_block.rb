module SemaphorBlock
  # * SavedQueryShare#share_unshare_documents
  #   "share_unshare_documents_#{id}"

  # * ZipRequest#zip_upload_and_notify
  #   "zip_upload_and_notify_#{zip_request_id}"

  # * ZipRequestDownloadFile.download
  #   "planning_zip_upload_worker_#{zip_request.id}"

  # * ImportDropboxFilesWorker#perform
  #   "dropbox_importing_#{dropbox_account.id}"

  # * FileSharedEventWorker#perform
  #   "add_event_for_#{opts[:user]}"

  # * FileSharedEventWorker#perform
  #   'restarting_regular_sender_worker'

  TIMEOUT = 5 * 60

  def self.run_exclusively_for(redis_semaphor_name)
    semaphore = Redis::Semaphore.new(redis_semaphor_name)

    res = nil

    if semaphore.lock(TIMEOUT)

      begin
        res = yield
      rescue
        semaphore.unlock
        raise $ERROR_INFO
      end

      semaphore.unlock

    else
      raise "semaphor lock timeout #{redis_semaphor_name}"
    end

    res
  end
end
