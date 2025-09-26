# encoding: utf-8
module ThumbnailMixin
  # Thumbnailable class required to implement:
  # * thumbnail_key=
  # * thumbnail_key
  # * id
  # That's it. This mixin does not save and doesn't know what saving is. It's up to the class (AR model, for instance)

  FORMATS = {
    f1: '70x70',
    f2: '170x170'
  }

  SALT = 'saltyslatysugarsalt'

  @@path_in_app = 'public/contact_thumbnails'

  class << self
    def path_in_app=(path)
      @@path_in_app = path
    end

    def absolute_root
      File.join(Rails.root, @@path_in_app)
    end
  end

  def move_thumbnail_from_another_thumbnailable(another_thumbnailable)
    copy_or_move_copy_thumbnail_from_another_thumbnailable another_thumbnailable, :move
  end

  def copy_thumbnail_from_another_thumbnailable(another_thumbnailable)
    copy_or_move_copy_thumbnail_from_another_thumbnailable another_thumbnailable, :copy
  end

  def copy_or_move_copy_thumbnail_from_another_thumbnailable(another_thumbnailable, action)
    extension = another_thumbnailable.thumbnail_key =~ /\.([^.]+)$/ ? Regexp.last_match(1) : ''
    generate_thumbnail_key extension

    each_absolute_file_and_its_format do |f, format|
      Rails.logger.debug "#{another_thumbnailable.absolute_path(format)} => #{f}"
      FileUtils.send(action, another_thumbnailable.absolute_path(format), f)
    end
  end

  def update_thumbnail(path_to_file, filename)
    clear_thumbnails
    extension = filename =~ /\.([^.]+)$/ ? Regexp.last_match(1) : ''
    generate_thumbnail_key extension
    Rails.logger.debug "copying #{path_to_file} => #{absolute_path}"
    FileUtils.copy(path_to_file, absolute_path)
    resize
  end

  def each_absolute_file_and_its_format
    yield absolute_path, nil
    FORMATS.keys.map { |format| yield self.absolute_path(format), format }
  end

  def delete_thumbnails
    if thumbnail_present?

      each_absolute_file_and_its_format do |f, _|
        if File.exist? f
          File.unlink f
          Rails.logger.debug "deleting #{f}"
        else
          Rails.logger.debug "does not exist #{f}"
        end
      end
    end
  end

  def clear_thumbnails
    if thumbnail_present?
      delete_thumbnails
      self.thumbnail_key = nil
    end
  end

  def thumbnail_present?
    !self.thumbnail_key.blank?
  end

  def thumbnail_key_with_prefix(format_prefix)
    "#{format_prefix}#{self.thumbnail_key}"
  end

  def absolute_path(format_prefix = '')
    File.join(ThumbnailMixin.absolute_root, thumbnail_key_with_prefix(format_prefix))
  end

  def web_path(format_prefix = '')
    File.join(@@path_in_app.sub(/^public/, ''), thumbnail_key_with_prefix(format_prefix))
  end

  protected

  def resize
    FORMATS.each do |key, format| # TO DO: refactor with ImageResize#resize
      outfile = File.new(absolute_path(key), 'wb')
      image = MiniMagick::Image.open(absolute_path)
      image.resize format
      image.write outfile
      outfile.flush
      outfile.close
    end
  end

  def timehexdigest
    Digest::SHA1.hexdigest "--#{SALT}--#{Time.zone.now}--"
  end

  def generate_thumbnail_key(extension)
    self.thumbnail_key = "#{self.class.to_s.downcase}_#{self.id}_#{timehexdigest}.#{extension}"
  end
end
