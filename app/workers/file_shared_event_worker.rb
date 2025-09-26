# encoding: utf-8
# This is the primary interface that the event queue presents to the application.
# The application sends share/revoke events to this worker
class FileSharedEventWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :incoming_share_events

  def self.program_async_task(action, library, action_author, user, docs, message = nil)
    message = message.to_s
    message = nil if message.blank?

    docs = [docs] unless docs.is_a?(Array)

    FileSharedEventWorker.perform_async(
      library:       library.id,
      file:          docs.map(&:id),
      user:          user.id,
      action_author: action_author.id,
      action:        action,
      timestamp:     Time.zone.now,
      message:       message
    )
  end

  def perform(opts)
    opts.symbolize_keys!
    opts[:timestamp] = Time.zone.parse opts[:timestamp]

    share_event_user_queue_manager = RedisRepresentation::ShareEventUserQueueManager.new

    SemaphorBlock.run_exclusively_for("add_event_for_#{opts[:user]}") do
      opts[:file].each do |file_id|
        share_event_user_queue_manager.add_event opts.merge(file: file_id)
      end
    end

    SemaphorBlock.run_exclusively_for('restarting_regular_sender_worker') do
      RegularSenderWorker.start_regular_task_if_needed
    end
  end
end
