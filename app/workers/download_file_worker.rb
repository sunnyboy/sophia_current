# encoding: utf-8
# for rake tasks, admin purposes
class DownloadFileWorker
  include Sidekiq::Worker

  sidekiq_options retry: 1, queue: :sophia_default

  def perform(target_name, db_link)
    unless File.exist?(target_name)
      command = "wget -q --no-check-certificate -O #{target_name} \"#{db_link}\""
      system command
    end
  end
end
