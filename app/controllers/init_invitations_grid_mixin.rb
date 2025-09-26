# encoding: utf-8
module InitInvitationsGridMixin
  def init_invitations_grid
    if current_user.invitations.where(library_id: @library).count > 0
      @invitations_grid = invitations_grid ['invitations.deleted_at is null and invited_by_id = ? and library_id =?  ', current_user, @library]
    end

    if can? :manage_all_users, Library
      @users_grid =  initialize_grid(User,
                                     include:     [:employments],
                                     name:        'gu',
                                     conditions:  ['employments.library_id = ? and users.id != ?', @library.id, current_user.id],
                                     order:       'name'
      )
    end
  end

  def invitations_grid(conditions, name = 'ginv')
    initialize_grid(Invitation,
                    include:     [:invited_by, :invitee],
                    name:        name,
                    conditions:  conditions,
                    order:       'completed_at'
    )
  end
end
