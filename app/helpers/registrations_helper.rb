# encoding: utf-8
module RegistrationsHelper
  def welcome_message_to_invited_users(invitation_code)
    if invitation_code && inv = Invitation.where(code: invitation_code).first

      content_tag :p, 'registration.welcome_message_to_invited_users'._(user: inv.invited_by.name), class: 'text-info'

    end
  end
end
