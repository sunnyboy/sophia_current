# caches URLs to files in Redis
# Used in RemoteFileStorage

# store key, url, expiry
# get key
# delete key

class FileHandling::FileUrlCache
  cattr_accessor :redis_hash

  self.redis_hash = 'sophia:url_cache'

  class StoredUrl < Struct.new(:url, :expiry)
    def current_time
      Time.zone.now
    end

    def expired?
      current_time >= expiry
    end

    def to_json
      [url, expiry].to_json
    end

    def self.from_json(json)
      url, expiry = JSON.parse(json)

      new(url, Time.zone.parse(expiry))
    end
  end

  def initialize
    @redis = SophiaRedis.connection
  end

  def store(key, url, expiry)
    @redis.hset(FileHandling::FileUrlCache.redis_hash, key, StoredUrl.new(url, expiry).to_json)
  end

  def size
    @redis.hlen FileHandling::FileUrlCache.redis_hash
  end

  def delete(key)
    @redis.hdel FileHandling::FileUrlCache.redis_hash, key
  end

  def delete_all
    @redis.hkeys(FileHandling::FileUrlCache.redis_hash).each{|key| delete key}
  end

  def get(key)
    if serialized = @redis.hget(FileHandling::FileUrlCache.redis_hash, key)
      stored_url = StoredUrl.from_json(serialized)
      if stored_url.expired?
        @redis.hdel FileHandling::FileUrlCache.redis_hash, key
        nil
      else
        stored_url.url
      end
    else
      false
    end
  end
end
