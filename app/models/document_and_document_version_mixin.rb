# encoding: utf-8
module DocumentAndDocumentVersionMixin
  def produce_file_paths_for_master_file(_relative_application_local_root, _document_id, _version, _name)
    FileHandling::Fp::MasterFilePaths.new(_relative_application_local_root, _document_id, nil, _version, _name).tap do |fp|
      if local_thumbnails?
        fp.secure_prefix_for_its_thumbnails = self.local_secure_path_prefix
      end
    end
  end

  private :produce_file_paths_for_master_file

  # possibly no reference to a concrete FileCache should be made here, to be decided
  def file_paths_for_master_file_in_local_file_cache
    file_paths_for_master_file FILE_CACHE_RELATIVE_APPLICATION_LOCAL_ROOT[:local]
  end

  def file_paths_for_master_file_in_zip_file_cache
    file_paths_for_master_file FILE_CACHE_RELATIVE_APPLICATION_LOCAL_ROOT[:zip]
  end

  def download_to_local_cache_if_not_there
    download_to_cache_if_not_there :local
  end

  def download_to_zip_cache_if_not_there
    download_to_cache_if_not_there :zip
  end

  def download_to_cache_if_not_there(cache_type)
    local_file_cache = FileHandling::LocalFileCache.new(FILE_CACHE_RELATIVE_APPLICATION_LOCAL_ROOT[cache_type])
    local_file_cache.download_to_cache self.url, self.file_paths_for_master_file_in_zip_file_cache
  end

  def url(opts = {})
    FileHandling::RemoteFileStorageSingletonInProcess.instance.url_for(file_paths_for_master_file, opts).to_s
  end

  def force_download_url
    url(force_download: true)
  end

  def url_to_thumbnail(format)
    paths = file_paths_for_master_file.thumbnail_paths_for_format(format)
    if local_thumbnails?
      FileHandling::LocalThumbnailStorageSingletonInProcess.instance.url_for paths
    else
      FileHandling::RemoteFileStorageSingletonInProcess.instance.url_for paths
    end
  end

  def has_thumbnail?(format)
    self.thumbnail_status.is_a?(Hash) && self.thumbnail_status[format].is_a?(Time)
  end

  def thumbnail_being_uploaded?(format)
    self.file_paths_for_master_file.thumbnailable? &&
      self.thumbnail_status.is_a?(Hash) &&
      (self.thumbnail_status[format].nil? || self.thumbnail_status[format] == :started)
  end

  def inspect_for_event
    "#{public_name}/#{name} #{content_type} Version #{version}"
  end

  def remote_thumbnails?
    !local_thumbnails?
  end

  # return all FilePaths instances for files stored remotely, for this very version
  def produce_all_paths_stored_remotely
    if local_thumbnails?
      [file_paths_for_master_file]
    else
      file_paths_for_master_file.self_and_all_thumbnail_paths
    end
  end

  def image_content_type?
    content_type && content_type =~ /^image\//i
  end
end
