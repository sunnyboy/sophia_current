require 'spec_helper'

describe User do

  it { should have_one(:dropbox_account)}

  it { should have_many(:shares)}
  it { should have_many(:shared_documents)}

  it { should have_many(:authored_shares)}

  it { should have_many(:employments)}
  it { should have_many(:libraries)}
  it { should belong_to(:position)}

  it { should have_many(:invitations)}
  it { should have_many(:invitations_received)}

  it { should have_many(:addresses)}
  it { should have_many(:telephones)}

  it { should have_and_belong_to_many(:groups)}

  it { should have_many(:deletion_requests)}

  it { should belong_to(:last_library)}

  it { should have_many(:saved_query_shares)}
  it { should have_many(:shared_saved_queries)}
  it { should have_many(:implicit_shares_of_own_queries)}

  describe "#assign_to_library" do

    let(:default_user){
      FactoryGirl.create(:user, :email => 'another@email.com').tap{|u|
        u.assign_to_library(wice).should be_true
      }
    }
    let(:wice){FactoryGirl.create(:library, :name => 'Wice', :code => 'WC')}


    it 'should assign to library' do
      default_user.libraries[0].should == wice
      wice.users[0].should == default_user
    end

    it 'should NOT make the user admin' do
      default_user.is_admin_for?(wice).should be_false
    end


    it 'should make the user reader' do
      default_user.is_reader_for?(wice).should be_true
    end


  end


  describe "#build_library" do
    before :all do
      @user = FactoryGirl.build(:user)

      @res = @user.build_library(:name => 'Pogio', :code => 'PG')
      @user.save!
    end

    it "creates a library" do

      @res.should be_an_instance_of(Library)
      @res.new_record?.should be_false
    end


    it "creates a membership" do
      @user.employments.count.should == 1
      @user.libraries.count.should == 1
      @user.libraries.first.name.should == 'Pogio'
      @res.users.count.should == 1
    end


    it "user has admin rights for the created library" do
      @user.employments[0].role.should == Employment::ROLES[:admin]

      @user.is_admin_for?(@res).should be_true
    end

    after :all do
      @user.destroy
    end


  end



end

# == Schema Information
#
# Table name: users
#
#  id                        :integer          not null, primary key
#  language                  :string(255)
#  name                      :string(255)
#  super_admin               :boolean
#  position_id               :integer
#  email                     :string(255)      default(""), not null
#  encrypted_password        :string(255)      default(""), not null
#  reset_password_token      :string(255)
#  reset_password_sent_at    :datetime
#  remember_created_at       :datetime
#  sign_in_count             :integer          default(0)
#  current_sign_in_at        :datetime
#  last_sign_in_at           :datetime
#  current_sign_in_ip        :string(255)
#  last_sign_in_ip           :string(255)
#  confirmation_token        :string(255)
#  confirmed_at              :datetime
#  confirmation_sent_at      :datetime
#  unconfirmed_email         :string(255)
#  created_at                :datetime         not null
#  updated_at                :datetime         not null
#  last_page_before_sign_out :text
#  setup_done                :boolean
#  ad_hoc                    :boolean          default(FALSE)
#  last_library_id           :integer
#  time_zone                 :string(255)
#

