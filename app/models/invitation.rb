# encoding: utf-8
class Invitation < ActiveRecord::Base
  acts_as_paranoid

  belongs_to :invited_by, class_name: User, inverse_of: :invitations
  belongs_to :invitee,    class_name: User

  belongs_to :library

  validates_presence_of :invited_by_id
  validates_presence_of :name
  # validates_presence_of :email
  validates :email, presence: true, email: true
  before_create :generate_code

  validate :validate_uniqueness_of_email, on: :create

  scope :completed, where('completed_at is not null')
  scope :pending, where('completed_at is null')

  scope :for_library, ->(library) { where(library_id: library) }

  scope :by_user, ->(user) { where(invited_by_id: user) }

  after_initialize do
    self.role ||= Employment::ROLES[:reader]
  end

  def self.setup_dummy_invitation(_user, invited_by, library)
    Invitation.new.tap do |invitation|
      invitation.invited_by = invited_by
      invitation.email      = _user.email
      invitation.name       = _user.name
      invitation.library    = library
      invitation.dummy_invitation = true
    end
  end

  def link_exisiting_user_from_other_libraries(user)
    finalize!(user)
    unless user.is_employed_at?(library)
      role_to_set = self.role ? Employment::ROLES_REVERSED[self.role] : nil
      user.assign_to_library(library, role_to_set)
    end
    true
  end

  def belongs_to_ad_hoc_user?
    invitee && invitee.ad_hoc?
  end

  def try_to_find_exisiting_user_in_other_libraries_and_link
    if user = User.where(email: self.email).where(ad_hoc: false).find(:first)
      link_exisiting_user_from_other_libraries user
      user
    end
  end

  def finalize!(user)
    LogWorker.program self.library, 'finalize',
                      subject: user, _object: self

    self.completed_at = Time.zone.now
    self.invitee      = user
    self.name         = user.name
    self.email        = user.email
    self.save
  end

  def generate_code
    self.code = ('%05d' % rand(99_999)) + invited_by_id.to_s
  end

  def inspect_for_event
    "#{name}<#{email}> invited by #{invited_by.name} as #{Employment::ROLES_REVERSED[role]}" +
      if completed_at
        " (accepted at #{completed_at})"
      else
        ''
      end
  end

  attr_accessor :dummy_invitation

  def validate_uniqueness_of_email
    return true if dummy_invitation
    if user = User.non_ad_hoc.where(email: self.email).includes(:employments).where(['employments.library_id = ?', self.library]).find(:first)
      if (emp = user.employment_for(self.library)) && emp.paused?
        errors.add(:email, 'invitation.errors.already_registered_and_paused'.__(email: self.email))
      else
        errors.add(:email, 'invitation.errors.already_registered'.__(email: self.email))
      end
      false
    elsif self.library && (inv = Invitation.where(email: self.email).where(library_id: self.library.id).find(:first))
      errors.add(:email, 'invitation.errors.already_invited'.__(user: inv.invited_by.name, email: self.email))
      false
    end
  end
end

# == Schema Information
#
# Table name: invitations
#
#  id                 :integer          not null, primary key
#  code               :string(255)
#  name               :string(255)
#  email              :string(255)
#  invited_by_id      :integer
#  invitee_id         :integer
#  arrived_to_site_at :datetime
#  completed_at       :datetime
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  deleted_at         :datetime
#  library_id         :integer
#  role               :integer
#
