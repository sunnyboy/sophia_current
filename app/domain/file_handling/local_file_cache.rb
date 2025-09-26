# Used to manage local file caches. Currently only one, but because LocalFileCache is instantiated
# with a path for the cache location, there can be many caches
# The current cache is FILE_CACHE_RELATIVE_APPLICATION_LOCAL_ROOT[:local]
# Look in config/initializers/config.rb

class FileHandling::LocalFileCache
  attr_reader :absolute_root

  def initialize(relative_application_local_root)
    @absolute_root = File.join(Rails.root, relative_application_local_root)

    FileHandling::CommonLocalFileOperationsMixin.create_directory_if_needed absolute_root
  end

  def copy_new_tempfile(tempfile, file_paths)
    tempfile.flush
    prepare_directories file_paths
    FileUtils.copy(tempfile.path, file_paths.full_absolute_path)
    tempfile.close
  end

  def prepare_directories(file_paths)
    FileHandling::CommonLocalFileOperationsMixin.create_directories file_paths
  end

  def download_to_cache(url, target_file_paths)
    unless File.exist?(target_file_paths.full_absolute_path)
      prepare_directories target_file_paths
      command = "wget -q --no-check-certificate -O \"#{target_file_paths.full_absolute_path}\" \"#{url}\""
      system command
    end

    unless File.exist?(target_file_paths.full_absolute_path)
      raise "download failed: #{url}"
    end

    target_file_paths.full_absolute_path
  end

  def remove_all_files_for_document_id(doc_id)
    document_id = doc_id.to_s
    raise "document_id must be a number, not '#{document_id}'" unless document_id =~ /^\d+$/
    to_delete = File.join(absolute_root, document_id)
    FileUtils.rm_r to_delete if File.exist?(to_delete)
  end

  # used in FileProcessingAfterUpload to delete all temporary files and leave just one main file
  def remove_all_other_files_in_directory_except_for(file_paths)
    full_absolute_path = file_paths.full_absolute_path

    dirname, filename = File.dirname(full_absolute_path), File.basename(full_absolute_path)

    files_not_to_delete = ['.', '..', filename]

    Dir.entries(dirname).reject{|e| files_not_to_delete.index e}.each do |e|
      FileUtils.rm File.join(dirname, e)
    end
  end
end
