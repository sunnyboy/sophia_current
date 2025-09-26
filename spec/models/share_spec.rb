require 'spec_helper'

describe Share do
  it { should belong_to(:share_owner)}
  it { should belong_to(:user)}
  it { should belong_to(:document)}

  it { should belong_to(:dynamic_saved_query_share)}

  it { should belong_to(:auto_group_sharing)}

  it { should validate_presence_of(:user_id)}
  it { should validate_presence_of(:document_id)}


  describe 'revoke' do

    let!(:another_user){FactoryGirl.build(:another_user)}

    let!(:document_of_a_library){FactoryGirl.create(:document_of_a_library)}
    let!(:user){FactoryGirl.create(:user)}

    let!(:ibm_user){
      FactoryGirl.create(:ibm_user).tap do |u|
        u.stub(:employment_for){double(:employment)}
      end
    }

    before do
      document_of_a_library.shared_to?(ibm_user).should be_false
      share = Share.share(another_user, ibm_user, document_of_a_library)
      share.should be_kind_of(Share)
      share.share_owner.should == another_user

    end

    it "revokes access to a document from a user" do
      document_of_a_library.shared_to?(ibm_user).should be_true
      Share.revoke(ibm_user, document_of_a_library)
      document_of_a_library.shared_to?(ibm_user).should be_false
    end

    it "does not revoke access to a document from a user with a block that returns a negative value" do
      document_of_a_library.shared_to?(ibm_user).should be_true
      Share.revoke(ibm_user, document_of_a_library){|share| nil}
      document_of_a_library.shared_to?(ibm_user).should be_true
    end



  end


  describe 'share' do

    let!(:another_user){
      FactoryGirl.create(:another_user).tap do |u|
        u.stub(:employment_for){double(:employment)} # warning: using the same employment for two users!
      end
    }

    let!(:document_of_a_library){
      FactoryGirl.create(:document_of_a_library).tap do |doc|
        doc.stub(:author).and_return(another_user)
        Share.create!(
          :user                      => another_user,
          :share_owner               => another_user,
          :document                  => doc,
          :implicit                  => true
        )
      end
    }

    let!(:user){FactoryGirl.create(:user)}

    let!(:ibm_user){
      FactoryGirl.create(:ibm_user).tap do |u|
        u.stub(:employment_for){double(:employment)}
      end
    }

    let(:share_message){'this is a share message'}

    context 'in a normal flow' do

      it "the author of the document is another user" do
        document_of_a_library.authored_by?(another_user).should be_true
        document_of_a_library.shared_to?(another_user).should be_true
      end


      it "initially the document is not shared" do
        document_of_a_library.shared_to?(ibm_user).should be_false
      end

      context 'after being run' do
        let!(:share){Share.share(another_user, ibm_user, document_of_a_library, message: share_message)}

        it "the document is shared to the user" do

          share.should be_kind_of(Share)
          document_of_a_library.shared_to?(ibm_user).should be_true

        end

        it "the share has been created not thanks to auto_user_sharing" do
          share.auto_user_sharing.should be_false
        end

        it "the share has been created not thanks to automatic_group_sharing" do
          share.created_thanks_to_automatic_group_sharing?.should be_false
        end


        it "the share owner is the initiator of the share" do
          share.share_owner.should == another_user
        end

        it "the share is explicit" do
          share.implicit.should be_false
        end

        it "the share message is correct" do
          share.message.should == share_message
        end


        context 'after making the document private' do

          before do
            document_of_a_library.public = false
            document_of_a_library.save
          end

          it "the document is still considered as shared to the user" do
            document_of_a_library.shared_to?(ibm_user).should be_true
          end

          it "but shared_to_and_not_frozen? will return false for the share receiver" do
            document_of_a_library.shared_to_and_not_frozen?(ibm_user).should be_false
          end

          it "shared_to_and_not_frozen? is true for the share owner" do
            document_of_a_library.shared_to_and_not_frozen?(another_user).should be_true
          end

          it "cannot be accessed via a public link without a session" do
            document_of_a_library.can_be_accessed_via_public_link_by_user?(nil).should be_false
          end

          it "cannot be accessed via a public link by the user to whom the doc is shared" do
            document_of_a_library.can_be_accessed_via_public_link_by_user?(ibm_user).should be_false
          end

          it "can be accessed via a public link by the owner of the doc" do
            document_of_a_library.can_be_accessed_via_public_link_by_user?(another_user).should be_true
          end

        end
      end

    end

    it "throws an exception when the user does not belong to this library" do
      lambda {
        Share.share(another_user, user, document_of_a_library)
      }.should raise_error(Share::IllegalShareRequest)
    end

    context 'when the doc is private' do

      before do
        document_of_a_library.public = false
        document_of_a_library.save
      end

      it "throws an exception " do
        lambda {
          Share.share(another_user, ibm_user, document_of_a_library)
        }.should raise_error(Share::IllegalShareRequest)
      end
    end

  end

  describe 'ad_hoc_share' do
    let!(:some_email){"someemail@gmail.com"}
    let!(:some_message){"this is \n a message"}
    let!(:share_owner){FactoryGirl.create(:another_user)}
    let!(:document_of_a_library){
      FactoryGirl.create(:document_of_a_library)
    }


    let!(:second_doc_of_the_same_library){
      FactoryGirl.build(:document_of_a_library2).tap{|doc|
        doc.library = document_of_a_library.library
        doc.save
      }
    }

    let!(:document_of_another_library){
      FactoryGirl.create(:document_of_apple)
    }

    before do
      @share = Share.ad_hoc_share(share_owner, some_email, document_of_a_library, some_message)
    end

    it "returns a share" do
      @share.should be_a(Share)
    end


    it "the share has a random code" do
      @share.ad_hoc_code.should be_true
    end

    it "the share has the correct message" do
      @share.message.should == some_message
    end

    it "creates a user" do
      @share.user.should be_true
    end

    it "the ad hoc user has an invitation now" do
      @share.user.invitations_received.for_library(document_of_a_library.library).count.should == 1
    end


    it "the user is ad hoc" do
      @share.user.ad_hoc.should be_true
    end

    it "the user belongs to this library" do
      @share.user.is_employed_at?(document_of_a_library.library).should be_true
    end

    it "the user is a reader for this library" do
      @share.user.is_reader_for?(document_of_a_library.library).should be_true
    end

    it "the document is shared to this user" do
      document_of_a_library.shared_to?(@share.user).should be_true
    end


    it "second share with the same email returns false" do
      share2 = Share.ad_hoc_share(share_owner, some_email, document_of_a_library)

      share2.should be_false
    end

    context 'after making the doc private' do

      before do
        document_of_a_library.public = false
        document_of_a_library.save
      end


      it "the document is still shared to this user" do
        document_of_a_library.shared_to?(@share.user).should be_true
      end


      it "but shared_to_and_not_frozen? will return false for the share receiver" do
        document_of_a_library.shared_to_and_not_frozen?(@share.user).should be_false
      end


    end

    context 'after adding a second share in the same library' do
      before do
        @second_share = Share.ad_hoc_share(share_owner, some_email, second_doc_of_the_same_library)
      end

      it 'the ad-hoc user has 2 shares' do
        @second_share.user.shares.count.should == 2
      end

      it "the ad hoc user still has one invitation for this library" do
        @second_share.user.invitations_received.for_library(second_doc_of_the_same_library.library).count.should == 1
      end

      it "the ad hoc user still has one invitation globally" do
        @second_share.user.invitations_received.count.should == 1
      end


      context 'after destroying the employment' do
        before do
          @ad_hoc_user = @second_share.user
          @library = second_doc_of_the_same_library.library
          @employment = @ad_hoc_user.is_employed_at?(@library)
          @employment.destroy_and_cleanup!
        end

        it 'the ad-hoc user is NOT destroyed' do
          ->{ User.find(@ad_hoc_user.id) }.should raise_error(ActiveRecord::RecordNotFound)
        end

      end

      context 'after revoking one of the two shares' do
        before do
          @ad_hoc_user = @second_share.user
          @library = second_doc_of_the_same_library.library
          @second_share.revoke
        end

        it 'the user still belongs to the library' do
          @ad_hoc_user.is_employed_at?(@library).should be_true
        end

        it 'the share is destroyed' do
          lambda {
            @second_share.reload
          }.should raise_error(ActiveRecord::RecordNotFound)
        end

        it 'one invitation is NOT destroyed' do
          @ad_hoc_user.invitations_received.count.should == 1
        end


        it 'the ad-hoc user is not destroyed' do
          ->{ User.find(@ad_hoc_user.id) }.should_not raise_error()
        end


        context 'after revoking the second of the two shares' do
          before do
            @last_invitation = @ad_hoc_user.invitations_received[0]
            @share.revoke
          end

          it 'the share is destroyed' do
            lambda {
              @share.reload
            }.should raise_error(ActiveRecord::RecordNotFound)
          end

          it 'the ad-hoc user is NOT destroyed' do
            ->{ User.find(@ad_hoc_user.id) }.should_not raise_error()
          end

          it 'the invitation is NOT destroyed' do
            ->{ Invitation.find(@last_invitation.id) }.should_not raise_error()
          end
        end
      end
    end


    context 'after adding a second share in another library' do
      before do
        @second_share = Share.ad_hoc_share(share_owner, some_email, document_of_another_library)
      end

      it 'the ad-hoc user has 2 shares' do
        @second_share.user.shares.count.should == 2
      end

      it 'the second doc is also shared to the user ' do
        @share.user.should == @second_share.user
        document_of_another_library.shared_to?(@share.user).should be_true
      end


      it ' the user now belongs to that library ' do
        @second_share.user.is_employed_at?(document_of_another_library.library).should be_true
      end

      it "the ad hoc user still has one invitation per library" do
        @second_share.user.invitations_received.for_library(document_of_a_library.library).count.should == 1
        @second_share.user.invitations_received.for_library(second_doc_of_the_same_library.library).count.should == 1
      end

      it "the ad hoc user has two invitations globally" do
        @second_share.user.invitations_received.count.should == 2
      end


      context 'after destroying the employment' do
        before do
          @ad_hoc_user = @second_share.user
          @library = document_of_another_library.library
          @employment = @ad_hoc_user.is_employed_at?(@library)
          @employment.destroy_and_cleanup!
        end

        it 'the user does not belong to the library' do
          @ad_hoc_user.reload
          @ad_hoc_user.is_employed_at?(@library).should be_false
        end

        it 'the share is destroyed' do
          lambda {
            @second_share.reload
          }.should raise_error(ActiveRecord::RecordNotFound)
        end

        it 'one invitation is destroyed' do
          @ad_hoc_user.invitations_received.count.should == 1
        end

        it 'the ad-hoc user is not yet destroyed' do
          ->{ User.find(@ad_hoc_user.id) }.should_not raise_error()
        end

      end

      context 'after revoking one of the two shares' do
        before do
          @ad_hoc_user = @second_share.user
          @library = document_of_another_library.library
          @second_share.revoke
        end

        it 'the user does not belong to the library' do
          @ad_hoc_user.reload
          @ad_hoc_user.is_employed_at?(@library).should be_true
        end

        it 'the share is destroyed' do
          lambda {
            @second_share.reload
          }.should raise_error(ActiveRecord::RecordNotFound)
        end

        it 'one invitation is destroyed' do
          @ad_hoc_user.invitations_received.count.should == 2
        end

        it 'the ad-hoc user is not yet destroyed' do
          ->{ User.find(@ad_hoc_user.id) }.should_not raise_error()
        end

      end


    end


    context 'after revoking the share' do
      before do
        @ad_hoc_user = @share.user
        @invitation = @ad_hoc_user.invitations_received[0]
        @share.revoke
      end

      it 'the share is destroyed' do
        lambda {
          @share.reload
        }.should raise_error(ActiveRecord::RecordNotFound)
      end

      it 'the invitation is NOT destroyed' do
        ->{ Invitation.find(@invitation.id) }.should_not raise_error()
      end


      it 'the ad-hoc user is NOT destroyed' do
        ->{ User.find(@ad_hoc_user.id) }.should_not raise_error()
      end
    end
  end

end

# == Schema Information
#
# Table name: shares
#
#  id                           :integer          not null, primary key
#  document_id                  :integer
#  user_id                      :integer
#  share_owner_id               :integer
#  message                      :text
#  implicit                     :boolean          default(FALSE)
#  created_at                   :datetime         not null
#  updated_at                   :datetime         not null
#  auto_group_sharing_id        :integer
#  auto_user_sharing            :boolean          default(FALSE)
#  ad_hoc                       :boolean          default(FALSE)
#  ad_hoc_code                  :string(255)
#  dynamic_saved_query_share_id :integer
#

