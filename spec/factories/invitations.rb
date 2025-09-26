# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :invitation do
    association :invited_by, :factory => :user, :name => 'Inviter', :email => 'inviter@inviter.com'
    # association :invitee, :factory => :user, :name => 'Invitee', :email => 'invitee@inviter.com'
    association :library, :factory => :library, :name => 'LibraryABC', :code => 'ABC'

    name 'invitee invitee'
    email 'invitee@invitee.com'
  end


  factory :invitation_with_predefined_role, class: Invitation do
    association :invited_by, :factory => :user, :name => 'Inviter', :email => 'another_inviter@inviter.com'
    association :library, :factory => :library, :name => 'LibraryXYZ', :code => 'XYZ'

    role 2

    name 'another invitee invitee'
    email 'another_invitee@invitee.com'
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

