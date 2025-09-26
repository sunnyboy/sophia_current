require 'spec_helper'

describe SavedQueryShare do
  it { should belong_to(:user)}
  it { should belong_to(:share_owner)}
  it { should belong_to(:saved_query)}

  it { should have_many(:document_shares)}

  it { should have_many(:sq_share_based_document_exceptions)}


  let!(:hp){
    FactoryGirl.create(:library_hp)
  }

  let!(:yuricson){
    FactoryGirl.create(:yuricson).tap do |yu|
      yu.assign_to_library(hp, :admin)
    end
  }

  let!(:another_hp_user){
    FactoryGirl.create(:user).tap do |yu|
      yu.assign_to_library(hp)
    end
  }


  let!(:ibm_user){
    FactoryGirl.create(:ibm_user)
  }


  let!(:project_a){
    FactoryGirl.create(:project_a).tap{|pr| pr.library = hp; pr.save}
  }

  let!(:project_b){
    FactoryGirl.create(:project_b).tap{|pr| pr.library = hp; pr.save}
  }

  let!(:project_c){
    FactoryGirl.create(:project_c)
  }

  let!(:category_a){
    FactoryGirl.create(:category_a).tap{|pr| pr.library = hp; pr.save}
  }

  let!(:category_b){
    FactoryGirl.create(:category_b).tap{|pr| pr.library = hp; pr.save}
  }

  let!(:category_c){
    FactoryGirl.create(:category_c)
  }


  let(:query_params){
    {
      "senders_documents.name"=>"[[null,\"peter\"]]",
      "contacts.name"=>"[[null,\"mary\"]]",
      "public_name"=>"doc name",
      "document_date"=>{
        "fr"=>"2013-04-01",
        "to"=>"2013-04-30"
      },
      "projects.code"   =>  "[[#{project_a.id},\"#{project_a.code}\"],[#{project_b.id},\"#{project_b.code}\"],[#{project_c.id},\"#{project_c.code}\"]]",
      "categories.code"   =>  "[[#{category_a.id},\"#{category_a.code}\"],[#{category_b.id},\"#{category_b.code}\"],[#{category_c.id},\"#{category_c.code}\"]]"
    }
  }

  let!(:sq){
    SavedQuery.build 'sq name', query_params, hp, yuricson
  }


  # just some prerequisites

  context 'prerequisites' do
    it 'SQ belongs to the correct library' do
      sq.library.should == hp
    end

    it 'users belongs to the right library' do
      yuricson.is_admin_for?(hp).should be_true
      another_hp_user.is_employed_at?(hp).should be_true
    end

    it 'SQ is shared to its creator' do
      sq.shared_to?(yuricson).should be_true
    end

    it 'SQ is NOT shared to another_user' do
      sq.shared_to?(another_hp_user).should be_false
    end

    it 'SQ is only shared to 1 person' do
      sq.shared_to_users.count.should == 1
      share = sq.saved_query_shares[0]
      share.share_owner.should == yuricson
      share.user.should == yuricson
    end


    # yuricson
    it 'the number of own queries of yuricson is 1' do
      yuricson.own_queries.of_library(hp).count.should == 1
      yuricson.number_of_own_saved_queries_for_library(hp).should == 1
    end


    it 'the number of authored SQ shares (of own queries) of yuricson to other people is 0' do
      yuricson.authored_shares.of_library(hp).count.should == 0
      yuricson.number_of_authored_query_shares_for_library(hp).should == 0
    end

    it 'the number of received SQ shares of yuricson from other people is 0' do
      yuricson.received_saved_query_shares.of_library(hp).count.should == 0
      yuricson.number_of_received_query_shares_for_library(hp).should == 0
    end


    # another_hp_user
    it 'the number of own queries of another_hp_user is 0' do
      another_hp_user.own_queries.of_library(hp).count.should == 0
      another_hp_user.number_of_own_saved_queries_for_library(hp).should == 0
    end


    it 'the number of authored SQ shares (of own queries) of another_hp_user to other people is 0' do
      another_hp_user.authored_shares.of_library(hp).count.should == 0
      another_hp_user.number_of_authored_query_shares_for_library(hp).should == 0
    end

    it 'the number of received SQ shares of another_hp_user from other people is 0' do
      another_hp_user.received_saved_query_shares.of_library(hp).count.should == 0
      another_hp_user.number_of_received_query_shares_for_library(hp).should == 0
    end


    # ibm_user
    it 'the number of own queries of ibm_user is 0' do
      ibm_user.own_queries.of_library(hp).count.should == 0
      ibm_user.number_of_own_saved_queries_for_library(hp).should == 0
    end


    it 'the number of authored SQ shares (of own queries) of ibm_user to other people is 0' do
      ibm_user.authored_shares.of_library(hp).count.should == 0
      ibm_user.number_of_authored_query_shares_for_library(hp).should == 0
    end

    it 'the number of received SQ shares of ibm_user from other people is 0' do
      ibm_user.received_saved_query_shares.of_library(hp).count.should == 0
      ibm_user.number_of_received_query_shares_for_library(hp).should == 0
    end


  end

  describe 'share' do
    context 'after being run' do
      let!(:share_to_another_user){
        SavedQueryShare.share(yuricson, another_hp_user, sq).tap{ sq.reload }
      }

      it 'SQ is still shared to its creator' do
        sq.shared_to?(yuricson).should be_true
      end

      it 'SQ is now shared to another_user' do
        sq.shared_to?(another_hp_user).should be_true
      end


      it 'the share has the correct owner' do
        share_to_another_user.share_owner.should == yuricson
      end

      it 'the share has the correct user' do
        share_to_another_user.user.should == another_hp_user
      end

      it 'the share is not implicit' do
        share_to_another_user.implicit.should be_false
      end


      it 'the number of own queries of yuricson is still 1' do
        yuricson.number_of_own_saved_queries_for_library(hp).should == 1
      end

      it 'the number of authored SQ shares (of own queries) of yuricson to other people is now 1' do
        yuricson.number_of_authored_query_shares_for_library(hp).should == 1
      end

      it 'the number of received SQ shares of yuricson from other people is still 0' do
        yuricson.number_of_received_query_shares_for_library(hp).should == 0
      end


      it 'the number of own queries of another_hp_user is still 0' do
        another_hp_user.number_of_own_saved_queries_for_library(hp).should == 0
      end


      it 'the number of authored SQ shares (of own queries) of another_hp_user to other people is still 0' do
        another_hp_user.number_of_authored_query_shares_for_library(hp).should == 0
      end

      it 'the number of received SQ shares of another_hp_user from other people is now 1' do
        another_hp_user.number_of_received_query_shares_for_library(hp).should == 1
      end



      context 'with a user beloging to a different library' do
        it 'an exception is thrown' do
          (->{SavedQueryShare.share(yuricson, ibm_user, sq)}).should raise_error(SavedQueryShare::IllegalShareRequest)
        end
      end

      describe 'revoke' do
        before do
          SavedQueryShare.revoke(another_hp_user, sq).tap{ sq.reload }
        end

        it 'SQ is not shared to another_user any more' do
          sq.shared_to?(another_hp_user).should be_false
        end

        it 'the number of own queries of yuricson is still 1' do
          yuricson.number_of_own_saved_queries_for_library(hp).should == 1
        end

        it 'the number of authored SQ shares (of own queries) of yuricson to other people is back to 0' do
          yuricson.number_of_authored_query_shares_for_library(hp).should == 0
        end

        it 'the number of received SQ shares of yuricson from other people is still 0' do
          yuricson.number_of_received_query_shares_for_library(hp).should == 0
        end


        it 'the number of own queries of another_hp_user is still 0' do
          another_hp_user.number_of_own_saved_queries_for_library(hp).should == 0
        end


        it 'the number of authored SQ shares (of own queries) of another_hp_user to other people is still 0' do
          another_hp_user.number_of_authored_query_shares_for_library(hp).should == 0
        end

        it 'the number of received SQ shares of another_hp_user from other people is back to 0' do
          another_hp_user.number_of_received_query_shares_for_library(hp).should == 0
        end
      end


      context 'after being run for the second time' do
        it 'no real sharing happens' do
          SavedQueryShare.share(yuricson, another_hp_user, sq).id.should == share_to_another_user.id
        end
      end

    end

  end



end

# == Schema Information
#
# Table name: saved_query_shares
#
#  id                            :integer          not null, primary key
#  message                       :text
#  implicit                      :boolean
#  saved_query_id                :integer
#  share_owner_id                :integer
#  user_id                       :integer
#  created_at                    :datetime         not null
#  updated_at                    :datetime         not null
#  last_accessed_at              :datetime
#  quick_access                  :boolean
#  dynamic                       :boolean
#  ad_hoc                        :boolean
#  ad_hoc_code                   :string(255)
#  sharing_unsharing_in_progress :datetime
#  count                         :integer
#
