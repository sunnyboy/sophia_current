# encoding: utf-8
class SqBindWorker
  include Sidekiq::Worker

  sidekiq_options retry: 1, queue: :emailing

  def perform(sq_id)
    if sq = SavedQuery.where(id: sq_id).find(:first)
      sq.bind!(async_dynamic_shares: true)
    end
  end
end
