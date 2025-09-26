require 'spec_helper'

describe Invitation do

  it { should belong_to(:invited_by)}
  it { should belong_to(:invitee)}
  it { should belong_to(:library)}


  let!(:invitation){FactoryGirl.create(:invitation)}
  let!(:invitation_with_predefined_role){FactoryGirl.create(:invitation_with_predefined_role)}

  it 'has the default role of reader' do
    Invitation.new.role.should == Employment::ROLES[:reader]
  end

  it 'is correctly formed' do
    invitation.library.should be_an_instance_of(Library)
    invitation.invited_by.should be_an_instance_of(User)
    invitation.invitee.should be_nil
  end


  it "should have a unique invitation code" do

    user = FactoryGirl.build(:user)

    user.save!

    other_invitation = Invitation.new(
      :invited_by => user,
      :email => 'qqq@qqq.com',
      :name => 'Peter Jackson'
    )

    other_invitation.save.should be_true

    other_invitation.code.should be_an_instance_of(String)

    other_invitation.code.size.should > 5


    other_invitation.code[5..-1].should == user.id.to_s

  end



  it 'should assign to library' do

    invitation_user_name = invitation.name
    invitation_email = invitation.email

    params = {
      'name' => 'some other name',
      'email' => 'some_other@email.com',
      'invitation' => invitation.code,
      'password' => 'qazqaz',
      'password_confirmation' => 'qazqaz'
    }

    user = User.new(params)

    user.save.should be_true

    user.is_employed_at?(invitation.library)

    invitation.reload

    invitation.completed_at.should be_true

    invitation.name.should  == params['name']
    invitation.email.should == params['email']

    invitation.name.should_not  == invitation_user_name
    invitation.email.should_not == invitation_email

  end


it 'should assign to library with a predefined role' do


    params = {
      'name' => 'some other name',
      'email' => 'some_other2@email.com',
      'invitation' => invitation_with_predefined_role.code,
      'password' => 'qazqaz',
      'password_confirmation' => 'qazqaz'
    }

    user = User.new(params)

    user.save!

    user.role_for(invitation_with_predefined_role.library).should == invitation_with_predefined_role.role

  end



  describe "for an existing user" do

    let!(:user_email){'some_other@email.com'}

    let!(:params){{
        'name' => 'some other name',
        'email' => user_email,
        'invitation' => invitation.code,
        'password' => 'qazqaz',
        'password_confirmation' => 'qazqaz'
    }}

    let!(:user){ User.create!(params) }

    it 'user is employed by the correct library' do
      user.is_employed_at?(invitation.library).should be_true
    end

    it 'for the same library fails' do

      new_invitation_for_the_same_email = Invitation.new(
        :invited_by => invitation.invited_by,
        :email => user_email,
        :name  => 'yet another other name',
        :library_id => invitation.library.id
      )

      new_invitation_for_the_same_email.save.should be_false

      new_invitation_for_the_same_email.errors[:email].should be_true

    end


    it 'for another library: assigns to library, does not invite' do


      another_library = Library.create!(:name => 'Wice', :code => 'WC')

      new_invitation_for_the_same_email = Invitation.new(
        :invited_by => invitation.invited_by,
        :email => user_email,
        :name  => 'yet another other name',
        :library_id => another_library.id
      )

      new_invitation_for_the_same_email.save.should be_true

      new_invitation_for_the_same_email.try_to_find_exisiting_user_in_other_libraries_and_link.should be_true

      new_invitation_for_the_same_email.completed_at.should be_true
      new_invitation_for_the_same_email.invitee.should == user

      new_invitation_for_the_same_email.name.should == user.name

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

