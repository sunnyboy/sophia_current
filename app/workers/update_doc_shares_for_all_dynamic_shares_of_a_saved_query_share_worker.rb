# encoding: utf-8
class UpdateDocSharesForAllDynamicSharesOfASavedQueryShareWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :sophia_default

  def perform(sq_id)
    if sq = SavedQuery.where(id: sq_id).find(:first)
      sq.update_doc_shares_for_all_dynamic_shares
    end
  end
end
