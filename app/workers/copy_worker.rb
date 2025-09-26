# encoding: utf-8
class CopyWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :sophia_default

  def perform(copy_task_id)
    copy_task = CopyTask.find copy_task_id

    Copying.copy copy_task

    UserMailer.copy_finished(copy_task).deliver
  end
end
