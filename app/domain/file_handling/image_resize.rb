# Resizes image files
# Takes FilePaths as arguments

module FileHandling::ImageResize
  class ConversionError < Exception
  end

  class << self
    def generate_all_thumbnails(file_paths)
      source_file_paths = file_paths.pdf? ? generate_image_of_the_first_page_of_a_pdf(file_paths) : file_paths

      file_paths.all_thumbnail_paths_for_file_paths.each do |thumbnail_file_paths|
        thumbnail_file_paths_without_secure_prefix = if thumbnail_file_paths.with_secure_prefix?
          thumbnail_file_paths.clone_without_secure_prefix
        else
          thumbnail_file_paths
        end

        if resize source_file_paths, thumbnail_file_paths_without_secure_prefix
          yield thumbnail_file_paths
        else
          return false
        end
      end
      true
    rescue ConversionError, MiniMagick::Error
      false
    end

    def generate_image_of_the_first_page_of_a_pdf(file_paths_source)
      intermediate_png_out_of_pdf_paths = file_paths_source.thumbnail_paths_for_intermediate_png_of_the_first_page_out_of_a_pdf

      command = "convert '#{file_paths_source.full_absolute_path}[0]' '#{intermediate_png_out_of_pdf_paths.full_absolute_path}' 2> /dev/null"

      Rails.logger.debug command

      if system(command)
        intermediate_png_out_of_pdf_paths
      else
        raise ConversionError.new("Thumbnail creation for PDF failed: #{command}")
      end
    end

    def resize(file_paths_source, file_paths_target)
      # puts "#{file_paths_source.full_absolute_path} -> #{file_paths_target.full_absolute_path}"

      outfile = File.new(file_paths_target.full_absolute_path, 'wb')
      image = MiniMagick::Image.open(file_paths_source.full_absolute_path)
      image.resize FileHandling::ImageResizeConfiguration::FORMATS[file_paths_target.format]
      image.write outfile
      outfile.flush
      outfile.close
      true
    rescue ConversionError, MiniMagick::Error
      if File.exist? file_paths_target.full_absolute_path
        File.unlink file_paths_target.full_absolute_path
      end
      false
    end
  end
end
