# encoding: utf-8
class DocumentSharedAdHocNotificationMailWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :emailing

  def perform(share_id)
    share = Share.find(share_id)
    UserMailer.document_shared_ad_hoc_notification(share).deliver
  end
end
