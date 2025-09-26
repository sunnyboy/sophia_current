# encoding: utf-8
class RoleChangedMailWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :emailing

  def perform(employment_id, old_role)
    UserMailer.role_changed(Employment.find(employment_id), old_role).deliver
  end
end
