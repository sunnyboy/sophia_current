# encoding: utf-8
class RegularSenderWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :sophia_default

  if Rails.env == 'development'
    CHECK_INTERVAL = 1.minutes
    QUEUEU_INACTIVITY = 1.minutes # RegularSenderWorker::QUEUEU_INACTIVITY
  else
    CHECK_INTERVAL = 5.minutes
    QUEUEU_INACTIVITY = 5.minutes # RegularSenderWorker::QUEUEU_INACTIVITY
  end

  def self.number_of_sheduled_regular_sender_workers
    Sidekiq::ScheduledSet.new.select { |j| j.klass == 'RegularSenderWorker' }.size
  end

  def self.start_regular_task_if_needed
    if number_of_sheduled_regular_sender_workers == 0
      Rails.logger.info('Sidekiq: launching RegularSenderWorker for the first time')
      RegularSenderWorker.perform_in(CHECK_INTERVAL)
    end
  end

  def perform
    Rails.logger.info('Sidekiq: RegularSenderWorker#perform checks for event queues ready to be sent')

    if RegularSenderWorker.number_of_sheduled_regular_sender_workers == 0
      Rails.logger.info('Sidekiq: re-launching RegularSenderWorker')
      RegularSenderWorker.perform_in(CHECK_INTERVAL)
    end

    share_event_user_queue_manager = RedisRepresentation::ShareEventUserQueueManager.new

    events_deleted, queues_deleted = share_event_user_queue_manager.delete_events_for_deleted_files_and_compact_queues!

    if events_deleted > 0 || queues_deleted > 0
      Rails.logger.info("Sidekiq: compacting queues: events_deleted: #{events_deleted}, queues_deleted: #{queues_deleted}")
    end

    n = 0
    share_event_user_queue_manager.keys_of_queues_inactive_for(QUEUEU_INACTIVITY).each do |queue_key|
      n += 1
      share_event_user_queue_manager.process_queue_of_user(queue_key) do |queue|
        if queue.user_ar
          UserMailer.batch_of_share_revoke_notifications(queue).deliver
        else
          Rails.logger.error("Atempting to send a share notification: user #{queue.user} was not found")
        end
      end
    end

    Rails.logger.info("Sidekiq: RegularSenderWorker processed queues: #{n}")
  end
end
