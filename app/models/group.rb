# encoding: utf-8
class Group < ActiveRecord::Base
  attr_accessible :library_id, :name
  belongs_to :library, inverse_of: :groups

  has_and_belongs_to_many :users

  has_many :auto_group_sharings, inverse_of: :group

  validates_presence_of :name
  validates_uniqueness_of :name, case_sensitive: false, scope: :library_id

  before_destroy :delete_related_auto_shares

  def delete_related_auto_shares
    auto_group_sharings.each do |auto_group_sharing|
      auto_group_sharing.revoke_access_for_related_shares
      auto_group_sharing.destroy
    end
  end

  def check_new_or_deleted_users
    users_before = self.users.clone

    yield

    users_after = self.users

    revoke_shares_for_deleted_users(users_before - users_after)
    share_to_new_users(users_after - users_before)
  end

  def inspect_for_event
    name
  end

  protected

  def revoke_shares_for_deleted_users(deleted_users)
    unless deleted_users.empty?
      auto_group_sharings.each do |auto_group_sharing|
        auto_group_sharing.revoke_access_for_related_shares_for_users(deleted_users)
      end
    end
  end

  def share_to_new_users(new_users)
    unless new_users.empty?
      auto_group_sharings.each do |auto_group_sharing|
        auto_group_sharing.share_to_new_users(new_users)
      end
    end
  end
end

# == Schema Information
#
# Table name: groups
#
#  id         :integer          not null, primary key
#  name       :string(255)
#  library_id :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
