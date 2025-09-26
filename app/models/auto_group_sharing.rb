# encoding: utf-8
class AutoGroupSharing < ActiveRecord::Base
  attr_accessible :employment_id, :group_id

  belongs_to :group, inverse_of: :auto_group_sharings
  belongs_to :employment, inverse_of: :auto_group_sharings

  has_many :shares, inverse_of: :auto_group_sharing

  def share_to_new_users(users)
    shares.each do |share|
      users.each do |user|
        Share.share(share.share_owner, user, share.document, auto_group_sharing: self)
        if SEND_NOTIFICATIONS_ABOUT_SHARES_CAUSED_BY_AUTOMATIC_SHARING
          FileSharedEventWorker.program_async_task(:share, share.document.library, share.share_owner, user, share.document) # group based auto sharing
        end
      end
    end
  end

  def revoke_access_for_related_shares_for_users(users)
    shares.where(user_id: users.map(&:id)).each do |share|
      if SEND_NOTIFICATIONS_ABOUT_SHARES_CAUSED_BY_AUTOMATIC_SHARING
        share.revoke_and_send_notification
      else
        share.revoke
      end
    end
  end

  def revoke_access_for_related_shares
    shares.each do |share|
      if SEND_NOTIFICATIONS_ABOUT_SHARES_CAUSED_BY_AUTOMATIC_SHARING
        share.revoke_and_send_notification
      else
        share.revoke
      end
    end
  end
end

# == Schema Information
#
# Table name: auto_group_sharings
#
#  id            :integer          not null, primary key
#  employment_id :integer
#  group_id      :integer
#
