# encoding: utf-8
namespace 'app' do
  # https://github.com/mperham/sidekiq/wiki/API

  task flush_redis: :environment do
    SophiaRedis.test_env_connection.flushdb
    SophiaRedis.default_env_connection.flushdb
    puts 'Redis db flushed'
  end

  def each_job
    stats = Sidekiq::Stats.new

    stats.queues.each do |queue_name, _size|
      q = Sidekiq::Queue.new(queue_name)
      q.each do |j|
        yield j
      end
    end
  end

  task get_stats_per_worker: :environment do
    table = Hash.new(0)

    each_job do |j|
      table[j.klass] += 1
    end

    table.sort { |a, b| b[1] <=> a[1] }.each do |klass, n|
      puts "#{klass}\t#{n}"
    end
  end

  task delete_jobs_of_worker: :environment do
    deleted = 0

    each_job do |job|
      if job.klass == ENV['WORKER']
        job.delete
        deleted += 1
      end
    end

    puts "deleted: #{deleted}"
  end

  def all_keys_matching_pattern(pattern)
    SophiaRedis.connection.keys(pattern)
  end

  def delete_all_keys_matching_pattern(pattern)
    c = SophiaRedis.connection
    all_keys_matching_pattern(pattern).each { |k| c.del(k) }
  end

  task :delete_all_sidekiq_data do
    c = SophiaRedis.connection
    (
      %w(queues schedule stat) +
       all_keys_matching_pattern('stat:processed*') +
      Sidekiq::Stats.new.queues.map { |n, _| "queue:#{n}" }
    ).each do |key|
      puts "deleting #{key}"
      c.del(key)
    end
  end

  task :delete_all_semaphores do
    delete_all_keys_matching_pattern('SEMAPHORE*')
  end

  task :delete_url_cache do
    delete_all_keys_matching_pattern('sophia:url_cache*')
  end

  task :delete_selected_docs_data do
    delete_all_keys_matching_pattern('sophia:selected_docs*')
  end

  task :delete_share_queue_data do
    delete_all_keys_matching_pattern('sophia:share_queues*')
    delete_all_keys_matching_pattern('sophia:share_queues_timestamps*')
  end
end
