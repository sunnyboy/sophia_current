# Various tools for file operations

module FileHandling::CommonLocalFileOperationsMixin
  class << self
    def create_directories(file_paths)
      file_paths.local_directories_containing_file.each do |dir|
        create_directory_if_needed dir
      end
    end

    def create_directory_if_needed(dir)
      if File.exist?(dir)
        unless File.directory?(dir)
          raise "Cannot create #{dir}: it is already present and is not a directory"
        end
      else
        Dir.mkdir dir
      end
    end
  end
end
