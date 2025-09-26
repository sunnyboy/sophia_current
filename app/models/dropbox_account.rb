# encoding: utf-8
class DropboxAccount < ActiveRecord::Base
  attr_accessible :user

  belongs_to :user

  has_many :dropbox_auto_imports, inverse_of: :dropbox_account

  validates_presence_of :user_id

  scope :configured, conditions: 'dropbox_user_id is not null and access_token is not null and not access_token_invalid'

  class << self
    def for_user(user)
      user.dropbox_account || DropboxAccount.create(user: user)
    end
  end

  def self.account_for_dropbox_user(db_id)
    self.where(dropbox_user_id: db_id).first
  end

  def configure!(access_token, dropbox_user_id)
    self.access_token = access_token
    self.dropbox_user_id = dropbox_user_id
    self.access_token_invalid = false
    self.save
  end

  def configured?
    dropbox_user_id && access_token && !access_token_invalid
  end

  def account_info
    client.account_info
  rescue DropboxAuthError
    access_revoked!
    nil
  end

  alias_method :verify_access, :account_info

  def access_has_been_revoked?
    access_token_invalid && dropbox_user_id && access_token
  end

  private

  def access_revoked!
    self.access_token_invalid = true
    save
  end

  def client
    DropboxClient.new(access_token)
  end
end

# == Schema Information
#
# Table name: dropbox_accounts
#
#  id                   :integer          not null, primary key
#  user_id              :integer
#  access_token         :string(255)
#  dropbox_user_id      :string(255)
#  access_token_invalid :boolean
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#
