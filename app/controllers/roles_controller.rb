# encoding: utf-8
class RolesController < ApplicationController
  before_filter :authenticate_user!

  def update
    employment = Employment.find(params[:employment_id])

    authorize! :change_roles, Employment
    authorize! :change_roles_of, employment.role

    old_role = employment.role

    if params[:user_role] && employment.change_role!(params[:user_role])
      LogWorker.program @current_library, 'role_change_from_' + Employment::ROLES_REVERSED[old_role].to_s, subject: @current_user_or_adhoc, _object: employment, recipient: employment.user
      RoleChangedMailWorker.perform_async(employment.id, old_role)
    end

    render nothing: true
  end
end
