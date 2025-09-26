# encoding: utf-8
class SqSharedMailWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :emailing

  def perform(share_id)
    if share  = SavedQueryShare.where(id: share_id).find(:first)
      UserMailer.sq_shared(share).deliver
    end
  end
end
