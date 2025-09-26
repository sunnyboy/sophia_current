# encoding: utf-8
module SophiaRedis
  class << self
    if Rails.env.test?
      def connection
        test_env_connection
      end
    else
      def connection
        default_env_connection
      end
    end

    def test_env_connection
      Redis.new(db: 1)
    end

    def default_env_connection
      Redis.new(db: 0) # this is the default anyway
    end
  end
end
