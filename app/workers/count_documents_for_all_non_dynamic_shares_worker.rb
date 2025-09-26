# encoding: utf-8
class CountDocumentsForAllNonDynamicSharesWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :sophia_default

  def perform(sq_id)
    if sq = SavedQuery.where(id: sq_id).find(:first)
      sq.count_documents_for_all_non_dynamic_shares
    end
  end
end
