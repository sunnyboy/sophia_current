module FileCleanupOnDeletion
  class << self
    def clean(all_remote_paths_to_destroy, doc_id, library_id, version, async = true)
      remove_thumbnails(async, doc_id)
      remove_all_remote_files async, all_remote_paths_to_destroy
      remove_all_local_files doc_id
      destroy_document_versions doc_id
      version.downto(1).each do |v|
        remove_index doc_id, library_id, v
      end
    end

    def remove_index(doc_id, library_id, version)
      Elastic::DocumentIndexer.new.remove_index_for_document doc_id, library_id, version
    end

    def remove_thumbnails(async, doc_id)
      local_thumbnail_storage(async).delete doc_id
    end

    def remove_all_remote_files(async, all_remote_paths_to_destroy)
      remote_file_storage(async).delete_multiple all_remote_paths_to_destroy
    end

    def remove_all_local_files(doc_id)
      FileHandling::LocalFileCache.new(FILE_CACHE_RELATIVE_APPLICATION_LOCAL_ROOT[:local]).remove_all_files_for_document_id doc_id
    end

    def destroy_document_versions(doc_id)
      DocumentVersion.where(document_id: doc_id).delete_all
    end

    def remote_file_storage(async)
      async ? FileHandling::RemoteFileStorage.new : FileHandling::RemoteFileStorageSingletonInProcess.instance
    end

    def local_thumbnail_storage(async)
      async ? FileHandling::LocalThumbnailStorage.new : FileHandling::LocalThumbnailStorageSingletonInProcess.instance
    end
  end
end
