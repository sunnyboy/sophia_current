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

class FileHandling::Fp::FilePaths
  def initialize(relative_application_local_root, file_id, secure_prefix, version, filename)
    @relative_application_local_root, @file_id, @secure_prefix, @version, @filename =
      relative_application_local_root, file_id.to_s, secure_prefix, version.to_s, filename
  end

  def self.[](file_id, version, filename)
    self.new(nil, file_id, nil, version, filename)
  end

  def clone_without_secure_prefix
    self.class.new(@relative_application_local_root, @file_id, nil, @version, @filename)
  end

  # [12,              2, 'doc.pdf']
  # [12, 'jy624drys', 2, 'doc.pdf']
  def as_a_simple_tuple
    [@file_id, @secure_prefix, @version, @filename].compact
  end

  # [12,              2, 'doc.pdf']
  # [12, 'jy624drys', 2, 'doc.pdf']
  def as_a_simple_tuple_url_escaped
    [@file_id, @secure_prefix, @version, ERB::Util.url_encode(@filename)].compact
  end

  def with_secure_prefix?
    @secure_prefix
  end

  def to_s
    raise 'rename me to #file_specific_path_fragment'
  end

  # '12/2/doc.pdf'
  # '12/jy624drys/2/doc.pdf'
  def file_specific_path_fragment
    @file_specific_path_fragment ||= File.join(*as_a_simple_tuple)
  end

  # '12/2/doc.pdf'
  # '12/jy624drys/2/doc.pdf'
  def file_specific_path_fragment_url_escaped
    @file_specific_path_fragment_url_escaped ||= File.join(*as_a_simple_tuple_url_escaped)
  end

  # '/var/www/rails/sophia/tmp/incoming'
  def absolute_root
    @_absolute_root ||= File.join(Rails.root, @relative_application_local_root)
  end

  # '/var/www/rails/sophia/tmp/incoming/12/2/doc.pdf'
  # '/var/www/rails/sophia/tmp/incoming/12/jy624drys/2/doc.pdf'
  def full_absolute_path
    @full_absolute_path ||= File.join(absolute_root, file_specific_path_fragment)
  end

  # '/var/www/rails/sophia/tmp/incoming/12/'
  def absolute_path_root_for_all_files_of_one_document
    @_absolute_path_root_for_all_files_of_one_document = File.join(absolute_root, @file_id)
  end

  # ['/var/www/rails/sophia/tmp/incoming/12', '/var/www/rails/sophia/tmp/incoming/12/2']
  # ['/var/www/rails/sophia/tmp/incoming/12', '/var/www/rails/sophia/tmp/incoming/12/jy624drys', '/var/www/rails/sophia/tmp/incoming/12/jy624drys/2']
  def local_directories_containing_file
    dirs = [absolute_path_root_for_all_files_of_one_document]
    if @secure_prefix
      dirs << File.join(dirs[-1], @secure_prefix)
    end
    dirs << File.join(dirs[-1], @version)
    dirs
  end

  def pdf?
    @filename =~ /\.pdf$/i
  end

  def pages?
    @filename =~ /\.pages$/i
  end

  def txt?
    @filename =~ /\.txt$/i
  end

  def image?
    @filename =~ /\.(jpe?g|gif|png)$/i
  end

  def media?
    @filename =~ /\.(mov|mp4|mp3|avi)$/i
  end

  def ms_office?
    @filename =~ /\.((docx?)|(ppt)|(xlsx?))$/i
  end

  def thumbnailable?
    image? || pdf?
  end
end
