# Only to be used from a web sever process, not from Sidekiq!
# make sure there is one global LocalThumbnailStorage instance per process

module FileHandling::LocalThumbnailStorageSingletonInProcess
  def self.instance
    @file_storage ||= FileHandling::LocalThumbnailStorage.new
  end
end
