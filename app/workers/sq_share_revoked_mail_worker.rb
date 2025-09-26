# encoding: utf-8
class SqShareRevokedMailWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :emailing

  def perform(library_id, sq_id, user_id)
    library   = Library.where(id: library_id).find(:first)
    sq        = SavedQuery.where(id: sq_id).find(:first)
    user      = User.where(id: user_id).find(:first)

    if library && sq && user
      UserMailer.sq_share_revoked(library, sq, user).deliver
    end
  end
end
