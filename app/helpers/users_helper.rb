# encoding: utf-8
module UsersHelper
  def role_name(employment)
    readable_role_name_for_role_id(employment.role)
  end

  def readable_role_name_for_role_id(role_id)
    ('employment.role.role' + role_id.to_s)._
  end

  def user_role_plain(user, library)
    if employment = user.employment_for(library)
      role_name(employment)
    end
  end

  def user_name_and_role(user, library)
    "#{user.name} [#{user_role_plain(user, library)}]"
  end

  def user_name_and_role_and_email(user, library)
    "#{user.name} [#{user_role_plain(user, library)}] #{user.email}"
  end

  def user_role_picker(user, library, opts = {})
    if user.super_admin?
      role_name_badge(readable_role_name_for_role_id(Employment::ROLES[:super_admin]))
    elsif employment = user.employment_for(library)
      if employment.active?
        if opts[:editable]
          render partial: 'roles/edit', locals: { user: user, employment: employment }
        else
          content_tag :span, role_name(employment), class: 'label label-info'

          role_name_badge(role_name(employment))
        end
      else
        content_tag :span, ('employment.status.status' + employment.status.to_s)._, class: 'label label-important'
      end
    end
  end

  def role_name_badge(role_name)
    content_tag :span, role_name, class:  'label label-info'
  end

  def render_library_name_and_role(library, user)
    if  user.super_admin?
      rolename = readable_role_name_for_role_id(Employment::ROLES[:super_admin])
      "#{library.name} [#{rolename.downcase}]"
    else
      employment = user.employment_for(library)
      "#{library.name} [#{role_name(employment).downcase}]"
    end
  end

  def library_name_and_role(library, user)
    library.name +
      ' ' +
      user_role_picker(user, library)
  end
end
