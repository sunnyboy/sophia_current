class UserMailer < ActionMailer::Base
  DEBUG_MODE = Rails.env == 'development'
  DEBUG_EMAIL = 'yuri.leikind@profy.be'

  add_template_helper(UsersHelper)

  default from: 'no-reply@coletia.com'

  def sq_shared(share)
    @share = share

    @recipient_name = @share.user.name

    @share_owner_name = @share.share_owner.name

    @saved_query_name = @share.saved_query.name

    @library_name = @share.saved_query.library.name

    @sq_url = if @share.user.ad_hoc?
      start_ah_session_with_sq_url(@share.saved_query.id, @share.ad_hoc_code || 123, @share.user.id, only_path: false)
    else
      open_sq_url(@share.saved_query, only_path: false)
    end

    mail(to: to(@share.user.email), subject: 'mail.sq.sq_shared_subject'._)
  end

  def sq_share_revoked(library, sq, user)
    @library, @sq, @user = library, sq, user

    mail(to: to(@user.email), subject: 'mail.sq.sq_share_revoked_subject'._)
  end

  def role_changed(employment, old_role)
    @old_role = "employment.role.role#{old_role}"._
    @new_role = "employment.role.role#{employment.role}"._
    @library  = employment.library
    @user     = employment.user
    @library_link = "<a href=\"#{library_redirect_url(@library, only_path: false)}\">#{@library.name}</a>".html_safe
    mail(to: to(@user.email), subject: 'invitations.email.role_changed_for_library'._(library: @library.name))
  end

  def copy_finished(copy_task)
    @from_library = copy_task.from_library.name
    @to_library   = copy_task.to_library.name
    @count        = copy_task.size
    @username     = copy_task.user.name

    subj_key, @message_key = if copy_task.move?
      ['copy_notification.docs_moved', 'copy_notification.n_docs_moved']
    else
      ['copy_notification.docs_copied', 'copy_notification.n_docs_copied']
    end

    mail(
      to:      to(copy_task.user.email),
      subject: subj_key._(count: @count)
    )
  end

  def linked_to_library_confirmation(invitation, library)
    @invitation = invitation
    @library = library
    @library_link = "<a href=\"#{library_redirect_url(@library, only_path: false)}\">#{@library.name}</a>".html_safe
    mail(to: to(invitation.email), subject: 'invitations.email.subject_linked_to_library'._)
  end

  def document_shared_ad_hoc_notification(share)
    @share = share
    mail(to: to(@share.user.email), subject: 'mail.shares.document_shared_subject'._)
  end

  def linked_to_library_and_document_shared_confirmation(library, sharer, share_to_user, doc, _message = nil)
    @library        = library
    @sharer         = sharer
    @share_to_user  = share_to_user
    @doc            = doc
    mail(to: to(share_to_user.email), subject: 'mail.shares.document_shared_subject'._)
  end

  def invitation_email(invitation, library)
    @invitation = invitation
    @library = library
    mail(
      to:       to(invitation.email),
      subject:  'invitations.email.subject_invitation'._,
      from:     "#{invitation.invited_by.name} <#{invitation.invited_by.email}>"
    )
  end

  def zip_generated(user, zip_request_id, ids_hash)
    @zip_request_id = zip_request_id
    @ids_hash = ids_hash
    @user = user
    mail(to: to(user.email), subject: 'zip_requests.notification_subject'._)
  end

  def membership_paused_confirmation(user, library)
    @library = library
    @user = user
    mail(to: to(user.email), subject: 'invitations.email.subject_membership_paused'._)
  end

  def membership_restarted_confirmation(user, library)
    @library = library
    @user = user
    mail(to: to(user.email), subject: 'invitations.email.subject_membership_restarted'._)
  end

  def membership_deleted_confirmation(user, library)
    @library = library
    @user = user
    mail(to: to(user.email), subject: 'invitations.email.subject_membership_deleted'._)
  end

  def membership_deleted_confirmation_to_library_admin(user, library, admin)
    @library = library
    @user = user
    @admin = admin
    mail(to: to(user.email), subject: 'invitations.email.subject_membership_deleted_for_admin'._)
  end

  # Legacy, not used
  # def document_shared_notification(sharer, share_to_user, doc, message = nil)
  #   @sharer, @share_to_user, @doc, @message = sharer, share_to_user, doc, message
  #   mail(:to => to(@share_to_user.email), :subject => "mail.shares.document_shared_subject"._)
  # end

  # Legacy, not used
  # def document_share_revoked_notification(sharer, share_to_user, doc)
  #   @sharer, @share_to_user, @doc = sharer, share_to_user, doc
  #   mail(:to => to(@share_to_user.email), :subject => "mail.shares.document_share_revoked_subject"._)
  # end

  ### New async stuff ###

  def batch_of_share_revoke_notifications(queue)
    @shares = queue.all_shares

    @revokes = queue.all_revokes

    @user = queue.user_ar

    subject = if @revokes.size > 0 && @shares.size > 0
      'mail.shares.documents_shared_and_revoked_subject'
    elsif @revokes.size > 0
      'mail.shares.documents_revoked_subject'
    else
      'mail.shares.documents_shared_subject'
    end

    mail(to: to(@user.email), subject: subject._)
  end

  private

  def to(email)
    DEBUG_MODE ? DEBUG_EMAIL : email
  end
end
