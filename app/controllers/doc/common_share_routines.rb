# encoding: utf-8
module Doc::CommonShareRoutines
  def share_ad_hoc(share_owner, doc, target_email, message)
    if doc.private?
      :cannot_share_private_doc
    elsif can? :share_ad_hoc, doc
      if share = Share.ad_hoc_share(share_owner, target_email, doc, message)
        DocumentSharedAdHocNotificationMailWorker.perform_async(share.id)
        LogWorker.program @current_library, 'ad_hoc_share', subject: share_owner, _object: doc, recipient: share.user
        share
      else
        :already_adhoc_shared
      end
    else
      :cannot_share_adhoc
    end
  end

  def share_to_normal_user(share_owner, library, doc, user, other_library, message)
    if doc.private?
      :cannot_share_private_doc
    elsif !can?(:share_ad_hoc, doc)
      :cannot_share
    elsif doc.shared_to?(user)
      :already_shared
    else
      if other_library

        # We already have the guy but we need to create an invitation in order to manage him

        invitation = Invitation.setup_dummy_invitation user, share_owner, library

        invitation.link_exisiting_user_from_other_libraries(user)

        user.reload
      end

      if share = Share.share(share_owner, user, doc, message: message)

        if other_library
          LinkedToLibraryAndDocumentSharedConfirmationMailWorker.perform_async(library.id, share_owner.id, user.id, doc.id, share.message)
          LogWorker.program library, 'share_to_other_library_user', subject: share_owner, _object: doc, recipient: user
        else
          LogWorker.program library, 'share', subject: share_owner, _object: doc, recipient: user
          FileSharedEventWorker.program_async_task(:share, library, share_owner, user, doc, share.message) # explicit
        end

        share
      else
        :deletion_request_present
      end

    end
  end

  def find_target_user_or_share_ad_hoc
    message       = nil
    user          = nil
    other_library = false

    if params[:share]

      free_input = params[:share][:share_to] ? params[:share][:share_to].strip : nil

      message = params[:share][:message]

      if params[:share][:user_id]
        user = User.non_ad_hoc.find_by_id(params[:share][:user_id])
      end

      if user.nil? && free_input

        if user = User.non_ad_hoc.find_by_email(free_input)

          unless user.is_employed_at?(@current_library)
            other_library = true
          end

        elsif free_input.valid_email?
          # AD HOC Sharing!!!

          yield free_input, message
        end
      end
    end

    [message, user, other_library]
  end
end
