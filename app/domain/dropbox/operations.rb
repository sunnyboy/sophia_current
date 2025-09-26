module Dropbox::Operations
  LibraryAndItsRootDirectory = Struct.new(:library, :dir) do
    def to_s
      "#{library.name} ->  /#{dir}"
    end

    def self.[](l, d)
      LibraryAndItsRootDirectory.new(l, d)
    end
  end

  class << self
    def run(dropbox_account)
      download_and_delete_each_source_file(dropbox_account) do |filename, _path, tempfile, library|
        puts "#{library.name} #{filename} #{tempfile}"
      end
    end

    # to be run once after an access to Dropbox has been granted
    def create_missing_library_directories(dropbox_account)
      client = client_for_dropbox_account(dropbox_account)
      libraries_with_directories, libraries_without_directories =
        get_libraries_with_directory_and_without(dropbox_account, client)

      create_directories_for_libraries(libraries_without_directories, client)
    end

    def delete_file(dropbox_account, path)
      client = client_for_dropbox_account(dropbox_account)
      client.file_delete(path)
    end

    def download_each_source_file(dropbox_account)
      client = client_for_dropbox_account(dropbox_account)

      each_new_file(dropbox_account) do |path, library|
        basename = File.basename(path)
        tempfile = Tempfile.new("auto-download-#{basename}")
        tempfile.binmode
        begin
          tempfile.write client.get_file(path)
        rescue DropboxError
          next
        end
        yield basename, path, tempfile, library
      end
    end

    def each_new_file(dropbox_account, client = nil)
      client ||= client_for_dropbox_account(dropbox_account)
      libraries_with_directories, libraries_without_directories =
        get_libraries_with_directory_and_without(dropbox_account, client)

      create_directories_for_libraries(libraries_without_directories, client)

      libraries_with_directories.map do |ld|
        files_in_directory("/#{ld.dir}", client) do |path|
          yield path, ld.library
        end
      end
    end

    private

    def files_in_directory(directory, client)
      metadata = client.metadata(directory)

      metadata_to_files(metadata).each{|path| yield path}

      metadata_to_directories(metadata).each do |directory_path|
        files_in_directory(directory_path, client) do |path|
          yield path
        end
      end
    end

    def metadata_to_files(metadata)
      metadata['contents'].reject{|file| file['is_dir'] || file['bytes']==0}.map{|file| file['path']}
    end

    def metadata_to_directories(metadata)
      metadata['contents'].select{|file| file['is_dir']}.map{|file| file['path']}
    end

    def get_libraries_with_directory_and_without(dropbox_account, client = nil)
      libraries = dropbox_account.user.libraries_with_upload_permissions

      client ||= client_for_dropbox_account(dropbox_account)

      root_metadata = client.metadata('/')

      all_directories = metadata_to_directories(root_metadata).map{|d| d[1..-1]}

      all_directories_with_downcased_names = all_directories.map(&:downcase)

      libraries.map do |library|
        if idx = all_directories_with_downcased_names.index(library.name.downcase)
          LibraryAndItsRootDirectory[library, all_directories[idx]]
        else
          library
        end
      end.partition{|found_object| found_object.is_a?(LibraryAndItsRootDirectory)}
    end

    def create_directories_for_libraries(libraries, client)
      libraries.map do |library|
        create_directory(client, library.name)
      end
    end

    def create_directory(client, name)
      client.file_create_folder("/#{name}")
    rescue DropboxError
    end

    def client_for_dropbox_account(dropbox_account)
      DropboxClient.new(dropbox_account.access_token)
    end
  end
end
