class RedisRepresentation::ShareEventUserQueueManager
  REDIS_HASH_KEY            = 'sophia:share_queues'
  REDIS_HASH_KEY_TIMESTAMPS = 'sophia:share_queues_timestamps'

  def initialize
    @redis = SophiaRedis.connection
  end

  def number_of_queues
    @redis.hlen REDIS_HASH_KEY
  end

  def process_queue_of_user(user)
    redis_queue_key = key(user)

    if existing_queue = get_queue(redis_queue_key)

      Rails.logger.info("Sidekiq: ShareEventUserQueueManager processes and deletes queue for user #{user}")

      yield existing_queue
      @redis.pipelined do
        @redis.hdel REDIS_HASH_KEY,            redis_queue_key
        @redis.hdel REDIS_HASH_KEY_TIMESTAMPS, redis_queue_key
      end
    end
  end

  def delete_events_for_deleted_files_and_compact_queues!(ar = DocumentBase)
    events_deleted = 0
    queues_deleted = 0
    all_queue_keys.each do |queue_key|
      q = RedisRepresentation::ShareEventUserQueue.from_json(@redis.hget(REDIS_HASH_KEY, queue_key))

      events_deleted_for_queue = q.delete_events_for_deleted_files!(ar)

      events_deleted += events_deleted_for_queue

      if q.empty?
        queues_deleted += 1
        delete_queue!(queue_key, q.user)
      elsif events_deleted_for_queue > 0
        save_queue(queue_key, q)
      end
    end
    [events_deleted, queues_deleted]
  end

  def last_event_timestamp_for_user(user_idx)
     ts = @redis.hget(REDIS_HASH_KEY_TIMESTAMPS, key(user_idx))
     ts ? Time.zone.parse(ts) : ts
  end

  def keys_of_queues_inactive_for(seconds, _now = Time.zone.now)
    all_queue_keys.select {|queue_key| queue_inactive_for?(queue_key, seconds, _now) }
  end

  def queue_header_inspect(k, q)
    now = Time.zone.now
    last_act = sprintf('%.1f', last_activity(k, now) / 60)

    "=== #{q.user_ar.name} ===\n" \
      "=== Last activity: #{last_act} minutes ago\n" +
      if queue_inactive_for?(k, RegularSenderWorker::QUEUEU_INACTIVITY, now)
        '=== Ready for processing!!! ==='
      else
        '=== Not ready for processing ==='
      end + "\n"
  end

  def dump
    all_queue_keys.map do |k|
      q = get_queue(k)
      queue_header_inspect(k, q) + get_queue(k).inspect
    end.join("\n\n")
  end

  def inspect
    all_queue_keys.map do |k|
      q = get_queue(k)
      queue_header_inspect(k, q) +
      "shares:    #{q.all_shares.size}\n" \
      "revokes:   #{q.all_revokes.size}"
    end.join("\n\n")
  end

  def add_event(opts = {})
    RedisRepresentation::ShareEvent::FIELDS.each do |field|
      if opts[field].nil? && field != :message
        raise "missing argument for an event: #{field}"
      end
    end

    user = opts[:user]

    event = RedisRepresentation::ShareEvent.new(opts)

    redis_queue_key = key(event[:user])

    new_queue = if serialized_existing_queue = @redis.hget(REDIS_HASH_KEY, redis_queue_key)
      q = RedisRepresentation::ShareEventUserQueue.from_json(serialized_existing_queue)
      q << event
      if q.empty?
        delete_queue!(redis_queue_key, user)
        nil
      else
        Rails.logger.info("Sidekiq: ShareEventUserQueueManager adds  event #{event.inspect}")
        q
      end
    else
      Rails.logger.info("Sidekiq: ShareEventUserQueueManager creates new queue for user #{user} with event #{event.inspect}")
      RedisRepresentation::ShareEventUserQueue.new(event)
    end

    if new_queue
      save_queue(redis_queue_key, new_queue)

      last_saved_timestamp = @redis.hget(REDIS_HASH_KEY_TIMESTAMPS, redis_queue_key)

      last_saved_timestamp = Time.zone.parse last_saved_timestamp if last_saved_timestamp

      if last_saved_timestamp.nil? || last_saved_timestamp < event[:timestamp] # saving the newest event timestamp
        @redis.hset(REDIS_HASH_KEY_TIMESTAMPS, redis_queue_key, event[:timestamp].to_json)
      end

    end
  end

  private

  def save_queue(redis_queue_key, queue)
    @redis.hset(REDIS_HASH_KEY, redis_queue_key, queue.to_json)
  end

  def delete_queue!(redis_queue_key, user)
    @redis.hdel REDIS_HASH_KEY,            redis_queue_key
    @redis.hdel REDIS_HASH_KEY_TIMESTAMPS, redis_queue_key
    Rails.logger.info("Sidekiq: ShareEventUserQueueManager deletes queue for user #{user}")
  end

  def queue_inactive_for?(queue_key, seconds, _now)
    last_activity(queue_key, _now) > seconds
  end

  def last_activity(queue_key, _now)
    _then =  last_event_timestamp_for_user(queue_key).to_time
    _now - _then
  end

  def get_queue(redis_queue_key)
    if serialized = @redis.hget(REDIS_HASH_KEY, redis_queue_key)
      RedisRepresentation::ShareEventUserQueue.from_json(serialized)
    end
  end

  def all_queue_keys
    @redis.hkeys(REDIS_HASH_KEY_TIMESTAMPS)
  end

  def key(user_id)
    (user_id.is_a?(String) && user_id =~ /^sophia:/) ? user_id : "sophia:#{user_id}"
  end
end
