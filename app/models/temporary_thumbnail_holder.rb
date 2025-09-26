# encoding: utf-8
class TemporaryThumbnailHolder
  include ThumbnailMixin

  attr_accessor :thumbnail_key

  attr_reader :id

  def save
  end

  def initialize(user)
    @id = user.id
  end

  def self.new_for_thumbnail_key(user, key)
    self.new(user).tap do |tth|
      tth.thumbnail_key = key
    end
  end
end
