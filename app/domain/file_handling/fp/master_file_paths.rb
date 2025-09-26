# FileHandling::Fp::FilePaths objects are the main abstraction and processing unit for all operations
# on file paths, used to communicate file locations between other file handling components

#   /var/www/rails/sophia/        tmp/incoming/                  12/   jy624drys/2/doc.pdf
#   |                    |                                   |                             |
#   |      Rails.root    |  relative_application_local_root  | file_specific_path_fragment |
#   |                                                        |                             |
#   |                 absolute_root                          |                             |
#   |           absolute_path_root_for_all_files_of_one_document     |
#   |                                   full_absolute_path                                 |

# FileHandling::Fp::FilePaths
#         < FileHandling::Fp::ThumbnailFilePaths
#         < FileHandling::Fp::MasterFilePaths

class FileHandling::Fp::MasterFilePaths < FileHandling::Fp::FilePaths
  attr_accessor :secure_prefix_for_its_thumbnails

  def thumbnail_paths_for_intermediate_png_of_the_first_page_out_of_a_pdf
    FileHandling::Fp::ThumbnailFilePaths.new(
      @relative_application_local_root,
      @file_id,
      nil,
      @version,
      @filename + '_pdf_' + FileHandling::ImageResizeConfiguration::DEFAULT_EXTENSION
    )
  end

  def thumbnail_paths_for_format(format)
    new_name = "#{format}_#{@filename}"
    new_name += FileHandling::ImageResizeConfiguration::DEFAULT_EXTENSION if pdf?
    FileHandling::Fp::ThumbnailFilePaths.new(@relative_application_local_root, @file_id, @secure_prefix_for_its_thumbnails, @version, new_name).tap do |paths|
      paths.format = format
    end
  end

  def all_thumbnail_paths_for_file_paths
    if thumbnailable?
      FileHandling::ImageResizeConfiguration::FORMATS.keys.map{|f| self.thumbnail_paths_for_format f}
    else
      []
    end
  end

  def self_and_all_thumbnail_paths
    [self] + all_thumbnail_paths_for_file_paths
  end

  def with_different_relative_application_local_root(new_relative_application_local_root)
    self.class.new(new_relative_application_local_root, @file_id, @secure_prefix, @version, @filename)
  end
end
