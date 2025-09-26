class SavedQueryShare < ActiveRecord::Base
  class IllegalShareRequest < Exception
  end

  attr_accessible :implicit, :message, :saved_query_id, :share_owner_id,
    :user_id, :saved_query, :user, :share_owner, :dynamic, :ad_hoc

  belongs_to :user, inverse_of:  :saved_query_shares
  belongs_to :share_owner, class_name:  'User'

  belongs_to :saved_query, inverse_of:  :saved_query_shares

  has_many :document_shares,
    inverse_of:   :dynamic_saved_query_share,
    class_name:   'Share',
    foreign_key:  'dynamic_saved_query_share_id'
    # dependent:    :destroy # This is done explicitly

  has_many :sq_share_based_document_exceptions,
    inverse_of: :saved_query_share,
    dependent:  :destroy

  has_one :hide_column_configuration, as: :column_configurable

  scope :ordered_by_last_accessed_at, order: 'saved_query_shares.last_accessed_at desc'

  scope :implicit, where(implicit: true)
  scope :explicit, where('implicit is null or implicit is false')

  scope :dynamic,    where(dynamic: true)
  scope :non_dynamic, where('dynamic is false or dynamic is null')

  include AdHocCodeGenerationMixin
  before_create :generate_ad_hoc_code

  def touch
    self.last_accessed_at = Time.zone.now
    self.save
  end

  def share_owner?(user)
    self.share_owner == user
  end

  def has_share_specific_document_exception_for?(doc)
    self.sq_share_based_document_exceptions.where(document_id:  doc).find(:first)
  end

  def add_share_specific_document_exception_for(doc)
    self.sq_share_based_document_exceptions.create(document: doc)
  end

  def inspect_for_event
    (dynamic ? 'dynamic ' : '') +  "sq share of SQ #{saved_query.id} #{saved_query.name}"
  end

  def redis_semaphor_name
    "share_unshare_documents#{self.id}"
  end

  # normally executed from Sidekiq
  def share_unshare_documents
    if self.user.is_admin_for?(saved_query.library)
      logger.debug("SavedQueryShare #{self.id}: user #{user.id} is admin or superadmin, no need to share/unshare")
      return
    end

    semaphor_key = "share_unshare_documents_#{id}"

    SemaphorBlock.run_exclusively_for(semaphor_key) do
      begin
        reload
      rescue ActiveRecord::RecordNotFound
        return nil
      end
      if sharing_unsharing_in_progress
        logger.info("SavedQueryShare #{self.id}: #{redis_semaphor_name} already in progress, dropping")
        return false
      end

      self.sharing_unsharing_in_progress = Time.zone.now
      self.save
    end

    current_document_ids = saved_query.documents.pluck(:id)

    document_shares_to_destroy = self.document_shares.reject{|doc_share| current_document_ids.include?(doc_share.document_id) }

    shared_docs = []

    saved_query.documents.find_each do |bound_document|
      bound_document_share_to_share_owner = bound_document.is_accessible_for?(share_owner)
      bound_document_share_to_user = bound_document.shared_to?(user)

      if bound_document_share_to_share_owner &&                        # the share owner still has access to the doc
          ! bound_document_share_to_user &&                            # the user doesn't have access to the doc
          bound_document.public? &&                                    # this is not a private doc
          ! has_share_specific_document_exception_for?(bound_document) # the doc does not have any document exceptions
        Share.share(share_owner, user, bound_document, dynamic_saved_query_share: self)

        shared_docs << bound_document

      elsif ! bound_document_share_to_share_owner &&                       # the share owner has lost access to the doc
            bound_document_share_to_user &&                                # but the user still has it
            bound_document_share_to_user.dynamic_saved_query_share == self # this is a dynamic share
        document_shares_to_destroy << bound_document_share_to_user
      end
    end

    if ! shared_docs.empty? && SEND_NOTIFICATIONS_ABOUT_SHARES_CAUSED_BY_SAVED_QUERIES
      FileSharedEventWorker.program_async_task(:share, saved_query.library, share_owner, user, shared_docs) # SQ driven sharing
    end

    unshare_documents document_shares_to_destroy

    self.sharing_unsharing_in_progress = nil
    self.save
  end

  def unshare_documents(document_shares_to_destroy)
    document_shares_to_destroy.each(&:revoke)

    if SEND_NOTIFICATIONS_ABOUT_SHARES_CAUSED_BY_SAVED_QUERIES
      FileSharedEventWorker.program_async_task(:revoke, saved_query.library, share_owner, user, document_shares.map(&:document)) # SQ driven sharing
    end
  end

  def revoke(async = true)
    if async
      DeleteSharesCreatedByDynamicSavedQueryWorker.perform_async(self.id)
    else
      SavedQueryShare.unshare_all_documents(self.id)
    end

    program_cleanup_for_later = ->{
      DeleteSharesCreatedByDynamicSavedQueryWorker.perform_in(2.minutes, self.id)
      DeleteSharesCreatedByDynamicSavedQueryWorker.perform_in(5.minutes, self.id)
    }

    begin
      reload
    rescue ActiveRecord::RecordNotFound
      program_cleanup_for_later.()
      return nil
    end

    if sharing_unsharing_in_progress
      # we have to make sure that if #share_unshare_documents is working while
      # we delete SavedQueryShare, all its doc shares are eventually destroyed
      program_cleanup_for_later.()
    end

    if self.hide_column_configuration
      self.hide_column_configuration.destroy
    end

    destroy.tap do
      CleaningUpAdHocUsers.remove_invitations_and_users_for_ad_hoc_on_zero_shares(self)
    end
  end

  def count_documents
    self.count = if self.user.is_admin_for?(self.saved_query.library)
      self.saved_query.documents.count
    else
      DocumentBase.includes(:shares).where([
        %!
          (shares.implicit is true or documents.public is true)
          and documents.library_id = ?
          and shares.user_id = ?
          and documents.id in (?)
        !, self.saved_query.library, self.user, self.saved_query.document_ids
      ]).count
    end
  end

  def count_documents!
    count_documents
    save
  end

  class << self
    # normally executed from Sidekiq
    def unshare_all_documents(sq_share_id)
      Share.delete_all(['shares.dynamic_saved_query_share_id = ?', sq_share_id])
    end

    def revoke(user, sq, async = true)
      if (share = SavedQueryShare.where(user_id: user.id).where(saved_query_id: sq.id).find(:first))
        share.revoke(async)
      end
    end

    def share(share_owner, user_to_share_to, sq, opts = {})
      if share = sq.shared_to?(user_to_share_to)
        return share
      end

      options = {
        message:   nil,
        implicit:  false
      }

      options.merge!(opts)

      if employment = user_to_share_to.employment_for(sq.library)

        SavedQueryShare.create!(
          user:         user_to_share_to,
          saved_query:  sq,
          share_owner:  share_owner,
          message:      options[:message],
          implicit:     options[:implicit],
          dynamic:      options[:dynamic],
          ad_hoc:       options[:ad_hoc]
        )
      else
        raise IllegalShareRequest.new("attempt to share a saved query of library #{sq.library.name} to a user #{user_to_share_to} who does not belong to this library")
      end
    end

    def ad_hoc_share(share_owner, email_to_share_to, sq, message = nil, dynamic = false)
      self.transaction do
        user = User.create_or_find_ad_hoc_user(email_to_share_to, sq.library, share_owner)

        share(share_owner, user, sq, ad_hoc: true, message: message, dynamic: dynamic)
      end
    end
  end
end

# == Schema Information
#
# Table name: saved_query_shares
#
#  id                            :integer          not null, primary key
#  message                       :text
#  implicit                      :boolean
#  saved_query_id                :integer
#  share_owner_id                :integer
#  user_id                       :integer
#  created_at                    :datetime         not null
#  updated_at                    :datetime         not null
#  last_accessed_at              :datetime
#  quick_access                  :boolean
#  dynamic                       :boolean
#  ad_hoc                        :boolean
#  ad_hoc_code                   :string(255)
#  sharing_unsharing_in_progress :datetime
#  count                         :integer
#
