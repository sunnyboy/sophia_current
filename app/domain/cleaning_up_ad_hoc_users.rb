# encoding: utf-8
module CleaningUpAdHocUsers
  class << self
    # currently disabled

    def remove_invitations_and_users_for_ad_hoc_on_zero_shares(doc_share_or_sq_share)
      if REMOVE_INVITATIONS_AND_USERS_FOR_AD_HOC_ON_ZERO_SHARES && doc_share_or_sq_share.ad_hoc?
        ad_hoc_user = doc_share_or_sq_share.user
        ad_hoc_user.remove_from_library_on_zero_shares_for_ad_hoc_users
        ad_hoc_user.commit_suicide_if_lonely!
      end
    end
  end
end
