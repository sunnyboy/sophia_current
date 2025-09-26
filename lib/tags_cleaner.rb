# encoding: utf-8
module TagsCleaner
  def self.clean
    ActiveRecord::Base.connection.execute %(
      delete tags
      from tags
      left join taggings on taggings.tag_id = tags.id
      where taggings.id is null
        )
  end
end
