# FileProcessingAfterUpload incapsulates all processing of a file after it has been uploaded
# Normally run from background
#
# FileHandling::FileProcessingAfterUpload.new(doc_id).run

class FileHandling::FileProcessingAfterUpload
  cattr_accessor :async, :default_storage

  @@async = true

  @@default_storage = :local
  # @@default_storage = :remote

  def initialize(doc_id, index = true)
    @doc_id = doc_id
    @index  = index
  end

  def run
    if @@async
      FileProcessingAfterUploadWorker.perform_async @doc_id, @index
    else
      run!
    end
  end

  def run!
    file_processing_after_upload_for_doc_id
  end

  def file_processing_after_upload_for_doc_id
    file_processing_after_upload DocumentBase.find(@doc_id)
  end

  # PROCESSING

  def file_processing_after_upload(doc)
    file_paths_for_master_file = doc.file_paths_for_master_file_in_local_file_cache

    if file_paths_for_master_file.thumbnailable?
      process_thumnbnails doc, file_paths_for_master_file
    end

    assign_attributes_from_name(doc)

    if @index
      DocumentIndexerWorker.perform_async(doc.id, file_paths_for_master_file.full_absolute_path)
    end

    remote_thumbnail_storage.store file_paths_for_master_file

    doc.uploaded_to_remote_storage_at = Time.zone.now
    doc.save.tap do
      FileHandling::PdfTextExtractor.extract doc
    end

    yield doc if block_given?

    finalize doc, file_paths_for_master_file
  end

  def assign_attributes_from_name(doc)
    library = doc.library
    name = doc.name

    save_it = false

    if name =~ /#project=(\d+)#/i
      if project = library.projects.where(id: Regexp.last_match(1)).first
        doc.projects << project
      end
    end

    if name =~ /#category=(\d+)#/i
      if category = library.categories.where(id: Regexp.last_match(1)).first
        doc.category = category
        save_it = true

      end
    end

    if name =~ /#from=(\d+)#/i
      if contact = library.contacts.where(id: Regexp.last_match(1)).first
        doc.senders << contact
      end
    end

    if name =~ /#to=(\d+)#/i
      if contact = library.contacts.where(id: Regexp.last_match(1)).first
        doc.recipients << contact
      end
    end

    if name =~ /#date=(\d\d-\d\d-\d\d\d\d)#/i
      begin
        doc.document_date = Date.parse(Regexp.last_match(1))
        save_it = true
      rescue ArgumentError
      end
    end

    doc.save if save_it
  end

  def process_thumnbnails(doc, file_paths_for_master_file)
    doc.local_thumbnails = @@default_storage == :local

    if doc.local_thumbnails?

      file_paths_for_master_file.secure_prefix_for_its_thumbnails =
        doc.local_secure_path_prefix = SecretySecret.generate_code(20)
    end

    set_all_thumbnail_statuses_to(doc, :started)

    # brew install ghostscript !!!
    general_status = FileHandling::ImageResize.generate_all_thumbnails(file_paths_for_master_file) do |thumbnail_file_paths|
      storage_for_thumbnails.store thumbnail_file_paths
      doc.thumbnail_status[thumbnail_file_paths.format] = Time.zone.now
      doc.save
    end

    if general_status # need to check individual thumbnails now

      at_least_one_error = false
      FileHandling::ImageResizeConfiguration::FORMATS.keys.each do |format|
        # if it is not a time, it is a failure
        if ! doc.thumbnail_status[format].is_a?(Time) && ! doc.thumbnail_status[format].is_a?(ActiveSupport::TimeWithZone)
          doc.thumbnail_status[format] = :error
          at_least_one_error = true
        end
      end

      doc.save if at_least_one_error

    else # it all failed
      set_all_thumbnail_statuses_to(doc, :error)
    end
  end

  def set_all_thumbnail_statuses_to(doc, status)
    FileHandling::ImageResizeConfiguration::FORMATS.keys.each do |format|
      doc.thumbnail_status[format] = status
    end
    doc.save
  end

  def finalize(doc, file_paths_for_master_file)
    # forcing to store the secure url to the thumbnail in cache
    if file_paths_for_master_file.thumbnailable? && FileHandling::RemoteFileStorage::USE_CACHE && doc.remote_thumbnails?
      doc.url_to_thumbnail(:f2)
    end

    FileHandling::LocalFileCache.new(FILE_CACHE_RELATIVE_APPLICATION_LOCAL_ROOT[:local])
        .remove_all_other_files_in_directory_except_for(file_paths_for_master_file)

    doc.processing_finished_at = Time.zone.now
    doc.save
    true
  end

  # STORAGE OBJECTS

  def storage_for_thumbnails
    @@default_storage == :local ? local_thumbnail_storage_for_thumbnails : remote_thumbnail_storage
  end

  # REMOTE

  def remote_thumbnail_storage
    @@async ? remote_file_storage_per_thead : remote_process_wide_thumbnail_storage
  end

  # to be used in a multithreaded environment (sidekiq)
  def remote_file_storage_per_thead
    @remote_file_storage_per_thead ||= FileHandling::RemoteFileStorage.new
  end

  # to be used from a web server process
  def remote_process_wide_thumbnail_storage
    FileHandling::RemoteFileStorageSingletonInProcess.instance
  end

  # LOCAL

  # def local_file_storage_for_thumbnails
  def local_thumbnail_storage_for_thumbnails
    @@async ? local_thumbnail_storage_per_thread : local_process_wide_file_storage
  end

  # to be used in a multithreaded environment (sidekiq)
  def local_thumbnail_storage_per_thread
    @local_thumbnail_storage_per_thread ||= FileHandling::LocalThumbnailStorage.new
  end

  # to be used from a web server process
  def local_process_wide_file_storage
    FileHandling::LocalThumbnailStorageSingletonInProcess.instance
  end
end
