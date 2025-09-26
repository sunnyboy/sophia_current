# FileHandling::Fp::FilePaths objects are the main abstraction and processing unit for all operations
# on file paths, used to communicate file locations between other file handling components

#   /var/www/rails/sophia/        tmp/incoming/                  12/jy624drys/2/doc.pdf
#   |                    |                                   |                             |
#   |      Rails.root    |  relative_application_local_root  | file_specific_path_fragment |
#   |                                                        |                             |
#   |                 absolute_root                          |                             |
#   |                                   full_absolute_path                                 |

# FileHandling::Fp::FilePaths
#         < FileHandling::Fp::ThumbnailFilePaths
#         < FileHandling::Fp::MasterFilePaths

class FileHandling::Fp::ThumbnailFilePaths < FileHandling::Fp::FilePaths
  attr_accessor :format

  def clone_without_secure_prefix
    super().tap do |cloned|
      cloned.format = self.format
    end
  end

  def with_different_relative_application_local_root(new_relative_application_local_root)
    self.class.new(new_relative_application_local_root, @file_id, @secure_prefix, @version, @filename).tap do |cloned|
      cloned.format = self.format
    end
  end
end
