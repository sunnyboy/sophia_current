# Stores thumbnails locally, provides urls and deletes local thumbnails
# Doesn't know about paths or object documents

# store(file_paths)
# url_for(file_paths)
# delete(file_id)

class FileHandling::LocalThumbnailStorage
  cattr_accessor :root_directory

  @@root_directory = '/public/thumbnails'

  @@root_directory_for_http = '/thumbnails'

  def initialize
    @root_directory = File.join(Rails.root, @@root_directory)

    FileHandling::CommonLocalFileOperationsMixin.create_directory_if_needed @root_directory
  end

  def store(source_file_paths)
    from = source_file_paths.clone_without_secure_prefix.full_absolute_path

    target_paths = source_file_paths.with_different_relative_application_local_root(@@root_directory)

    FileHandling::CommonLocalFileOperationsMixin.create_directories target_paths

    to = target_paths.full_absolute_path

    # puts "#{from} => #{to}"

    FileUtils.copy(from, to)
  end

  def url_for(file_paths)
    File.join(@@root_directory_for_http, file_paths.file_specific_path_fragment_url_escaped)
  end

  def delete(file_id)
    path_to_delete = File.join(@root_directory, file_id.to_s)

    if File.exist? path_to_delete
      log "Deleting locally #{path_to_delete}"

      FileUtils.rm_r path_to_delete
    end
  end

  protected

  def log(msg)
    Rails.logger.info "S3: #{msg}"
  end
end
