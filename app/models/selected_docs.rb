# encoding: utf-8
module SelectedDocs
  class << self
    NAMESPACE = 'sophia:selected_docs'

    def remember(docs, user_id)
      SophiaRedis.connection.sadd redis_set_name(user_id), docs
    end

    def forget(docs, user_id)
      SophiaRedis.connection.srem redis_set_name(user_id), docs
    end

    def remembered(user_id)
      SophiaRedis.connection.smembers redis_set_name(user_id)
    end

    def remembered?(doc_id, user_id)
      SophiaRedis.connection.sismember redis_set_name(user_id), doc_id.to_s
    end

    private

    def redis_set_name(user_id)
      "#{NAMESPACE}:u#{user_id}"
    end
  end
end
