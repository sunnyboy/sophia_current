# encoding: utf-8
class Share < ActiveRecord::Base
  class IllegalShareRequest < Exception
  end

  scope :implicit,     where(implicit:  true)
  scope :non_implicit, where(implicit:  false)

  scope :non_ad_hoc, where(ad_hoc:  false)
  scope :ad_hoc,     where(ad_hoc:  true)

  belongs_to :user, inverse_of:  :shares
  belongs_to :document, class_name: 'DocumentBase', inverse_of: :shares

  belongs_to :auto_group_sharing, inverse_of: :shares

  belongs_to :share_owner, inverse_of: :authored_shares, class_name: 'User'

  belongs_to :dynamic_saved_query_share, inverse_of: :document_shares, class_name: 'SavedQueryShare'

  validates_presence_of :user_id
  validates_presence_of :document_id
  validates_presence_of :share_owner

  # attr_accessible :document_id, :message, :user_id

  acts_as_textile :message

  include AdHocCodeGenerationMixin
  before_create :generate_ad_hoc_code

  def revoke
    self.destroy.tap do
      CleaningUpAdHocUsers.remove_invitations_and_users_for_ad_hoc_on_zero_shares(self)
    end
  end

  def created_thanks_to_automatic_group_sharing?
    auto_group_sharing_id
  end

  def revoke_and_send_notification
    revoke
    FileSharedEventWorker.program_async_task(:revoke, document.library, share_owner, user, document) # called from Group#revoke_shares_for_deleted_users and Group#share_to_new_users
  end

  def forced_by_dynamic_saved_query?
    dynamic_saved_query_share
  end

  def destroy_and_add_share_specific_document_exception_for_if_share_caused_by_dynamic_sq_share!
    if sq_share = self.forced_by_dynamic_saved_query?
      sq_share.add_share_specific_document_exception_for(document)
    end
    self.destroy
  end

  class << self
    def share(share_owner, user_to_share_to, document, opts = {})
      if share = document.shared_to?(user_to_share_to)
        return share
      end

      if user_to_share_to.deletion_requests.where('deletion_requests.document_id = ? ', document.id).first
        return false
      end

      options = {
        message:                   nil,
        implicit:                  false,
        auto_group_sharing:        nil,
        auto_user_sharing:         false,
        dynamic_saved_query_share: nil
      }

      options.merge!(opts)

      if document.private? && !options[:implicit]
        fail IllegalShareRequest.new('Attempt to share a private file')
      end

      if employment = user_to_share_to.employment_for(document.library)
        Share.create!(
          user:                       user_to_share_to,
          document:                   document,
          share_owner:                share_owner,
          message:                    options[:message],
          implicit:                   options[:implicit],
          auto_group_sharing:         options[:auto_group_sharing],
          auto_user_sharing:          options[:auto_user_sharing],
          ad_hoc:                     options[:ad_hoc],
          dynamic_saved_query_share:  options[:dynamic_saved_query_share]
        )
      else
        fail IllegalShareRequest.new("attempt to share a doc of library #{document.library.name} to a user #{user_to_share_to} who does not belong to this library")
      end
    end

    def revoke(user, document)
      if (share = Share.where(user_id: user.id).where(document_id: document.id).find(:first)) && (!block_given? || yield(share))
        share.revoke
      end
    end

    def ad_hoc_share(share_owner, email_to_share_to, document, message = nil)
      self.transaction do
        user = User.create_or_find_ad_hoc_user(email_to_share_to, document.library, share_owner)

        if document.shared_to?(user)
          false # no share action took place
        else
          share(share_owner, user, document, ad_hoc: true, message: message)
        end
      end
    end
  end
end

# == Schema Information
#
# Table name: shares
#
#  id                           :integer          not null, primary key
#  document_id                  :integer
#  user_id                      :integer
#  share_owner_id               :integer
#  message                      :text
#  implicit                     :boolean          default(FALSE)
#  created_at                   :datetime         not null
#  updated_at                   :datetime         not null
#  auto_group_sharing_id        :integer
#  auto_user_sharing            :boolean          default(FALSE)
#  ad_hoc                       :boolean          default(FALSE)
#  ad_hoc_code                  :string(255)
#  dynamic_saved_query_share_id :integer
#
