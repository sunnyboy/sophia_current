# Only to be used from a web sever process, not from Sidekiq!
# make sure there is one global RemoteFileStorage instance per process

module FileHandling::RemoteFileStorageSingletonInProcess
  def self.instance
    @file_storage ||= FileHandling::RemoteFileStorage.new
  end
end
