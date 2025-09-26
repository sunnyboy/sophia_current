# encoding: utf-8
class AutoSharingConfigurationsController < ApplicationController
  before_filter :authenticate_user!

  def update
    @user = current_user

    if @current_library
      if params['to_share_employments']
        @current_employment.share_to_employments = @current_library.employments.find(params['to_share_employments'])
      else
        @current_employment.share_to_employments = []
      end

      auto_group_sharings_before_deletion = @current_employment.auto_group_sharings.clone

      if params['to_share_groups']
        @current_employment.share_to_groups = @current_library.groups.find(params['to_share_groups'])
      else
        @current_employment.share_to_groups = []
      end

      (auto_group_sharings_before_deletion - @current_employment.auto_group_sharings(true)).each(&:revoke_access_for_related_shares)

      LogWorker.program @current_library, 'edit_auto_sharing', subject: @current_user_or_adhoc
    end
    render nothing: true
    # redirect_to edit_profile_path, :notice => 'profiles.updated'._
  end
end
