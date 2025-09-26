# configuration of image thumbnails

module FileHandling::ImageResizeConfiguration
  FORMATS = {
    # :f1 => '70x70', # not used now
    f2: '100x100',
    # :f3 => '190x190', # not used now
    f4: '560x>'
  }

  DEFAULT_EXTENSION = '.png'

  def self.format_count
    FORMATS.size
  end
end
