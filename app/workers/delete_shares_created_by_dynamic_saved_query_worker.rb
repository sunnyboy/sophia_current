# encoding: utf-8
class DeleteSharesCreatedByDynamicSavedQueryWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :sophia_default

  def perform(sq_share_id)
    SavedQueryShare.unshare_all_documents(sq_share_id)
  end
end
