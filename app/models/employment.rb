# encoding: utf-8
class Employment < ActiveRecord::Base
  ROLES = {
    super_admin:  1,
    admin:        2,
    collaborator: 3,
    author:       4,  #=> was 3
    editor:       5,  #=> was 4
    reader:       6   #=> was 5
  }

  ROLES_REVERSED = ROLES.reverse

  MERE_MORTAL_ROLES = ROLES.clone
  MERE_MORTAL_ROLES.delete(:super_admin)

  STATUSES = {
    active: 1,
    paused: 2
  }

  belongs_to :user, inverse_of: :employments
  belongs_to :library, inverse_of: :employments

  has_many :auto_user_sharings, inverse_of: :employment, dependent: :destroy
  has_many :auto_group_sharings, inverse_of: :employment, dependent: :destroy

  has_many :share_to_employments,  through: :auto_user_sharings,  source: :share_to_employment, include: :user
  has_many :share_to_groups,       through: :auto_group_sharings, source: :group

  has_many :grid_states, dependent: :destroy, inverse_of: :employment

  # TODO: solve the problem with migrations
  scope :admins,  where(role: ROLES[:admin])
  scope :readers, where(role: ROLES[:reader])

  scope :no_ad_hoc, includes(:user).where('users.ad_hoc is null or users.ad_hoc is false')

  scope :active, conditions: ['status is null or status = ? ', STATUSES[:active]]

  def self.changeable_roles_for(role_of_user_who_changes_things, is_superadmin)
    roles = ROLES.values
    higher_than = is_superadmin ? 1 : role_of_user_who_changes_things
    roles.select { |r| r > higher_than }
  end

  def share_to_users
    share_to_employments.map(&:user)
  end

  def name
    user.name
  end

  def after_initialize
    self.role ||= ROLES[:reader]
  end

  def active?
    status.nil? || status == 1
  end

  def paused?
    status == 2
  end

  def pause!
    self.status = STATUSES[:paused]
    save
  end

  def activate!
    self.status = STATUSES[:active]
    save
  end

  def update_qa_visibility!(new_state)
    unless self.qa_visible == new_state
      self.qa_visible = new_state
      self.save
    end
  end

  def has_received_document_shares?
    !has_no_received_document_shares?
  end

  def has_no_received_document_shares?
    user.shares_with_documents_included.of_library(library).count == 0
  end

  def change_role!(new_role)
    Employment.transaction do
      new_role = ROLES[new_role] if new_role.class == Symbol
      self.role = new_role
      save!.tap do
        if self.role == ROLES[:super_admin]
          self.user.super_admin = true
          self.user.save!
        end
      end
    end
  end

  def toggle_status!
    if active?
      pause!
    else
      activate!
    end
  end

  def cleanup!(async = true)
    _user = self.user

    # remove received invitations
    _user.invitations_received.for_library(self.library).each(&:destroy)

    # remove created saved queries
    _user.own_queries.of_library(self.library).each { |q| q.destroy_and_revoke_all_shares!(async) }

    # remove received saved query shares
    _user.received_saved_query_shares.of_library(self.library).each(&:destroy)

    # remove received document shares
    _user.shares_with_documents_included.of_library(library).each(&:destroy)
  end

  def destroy_and_cleanup!(async = true)
    cleanup!(async)

    self.destroy.tap do
      self.user.commit_suicide_if_lonely!
    end
  end

  def inspect_for_event
    "#{user.name} in #{library.name}, #{ROLES_REVERSED[role]}"
  end
end

# == Schema Information
#
# Table name: employments
#
#  id              :integer          not null, primary key
#  user_id         :integer
#  library_id      :integer
#  status          :integer
#  role            :integer
#  qa_visible      :boolean
#  filters_visible :boolean
#
