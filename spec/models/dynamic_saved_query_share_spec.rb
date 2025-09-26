require 'spec_helper'

describe 'Dynamic Saved Query Share' do

  let!(:hp){
    FactoryGirl.create(:library_hp)
  }

  let!(:document_creator){
    FactoryGirl.create(:ibm_user).tap do |u|
      u.assign_to_library(hp, :author)
    end
  }


  let!(:sq_share_owner){
    FactoryGirl.create(:yuricson).tap do |yu|
      yu.assign_to_library(hp, :author)
    end
  }

  let!(:sq_share_receiver){
    FactoryGirl.create(:user).tap do |yu|
      yu.assign_to_library(hp)
    end
  }

  let!(:tempfile){
    double('tempfile')
  }

  # doc1 doc2  doc3  doc4  doc5  doc6
  %w(axx ayy   azz   hhh   aww   aqq ).each_with_index do |name, idx|

    let!("doc#{idx + 1}"){
      DocumentFile.create(
        :name         => "#{name}.doc",
        :public       => true,
        :size         => 666,
        :content_type => 'application/ms-word',
        :author       => document_creator,
        :library      => hp,
        :tempfile     => tempfile
      )
    }

  end


  let!(:sq){
    SavedQuery.build 'sq name', { "public_name"=>"a" }, hp, sq_share_owner
  }

  before do
    Share.share(document_creator, sq_share_owner, doc1)
    Share.share(document_creator, sq_share_owner, doc2)
    Share.share(document_creator, sq_share_owner, doc3)
    Share.share(document_creator, sq_share_owner, doc4)

    Share.share(document_creator, sq_share_receiver, doc3)
    Share.share(document_creator, sq_share_receiver, doc4)
    Share.share(document_creator, sq_share_receiver, doc5)

    sq.bind!
  end


  # just some prerequisites before the main dish is served

  context 'before the SQ is shared' do

    it 'docs 1-4 are shared to sq_share_owner' do
      doc1.shared_to?(sq_share_owner).should be_true
      doc2.shared_to?(sq_share_owner).should be_true
      doc3.shared_to?(sq_share_owner).should be_true
      doc4.shared_to?(sq_share_owner).should be_true
    end

    it 'docs 5 and 6 are not shared to sq_share_owner' do
      doc5.shared_to?(sq_share_owner).should be_false
      doc6.shared_to?(sq_share_owner).should be_false
    end

    it 'doc3, doc4, doc5 are shared to sq_share_receiver' do
      doc3.shared_to?(sq_share_receiver).should be_true
      doc4.shared_to?(sq_share_receiver).should be_true
      doc5.shared_to?(sq_share_receiver).should be_true
    end

    it 'doc1, doc2, doc6 are NOT shared to sq_share_receiver' do
      doc1.shared_to?(sq_share_receiver).should be_false
      doc2.shared_to?(sq_share_receiver).should be_false
      doc6.shared_to?(sq_share_receiver).should be_false
    end

    it 'SQ is shared to its creator' do
      sq.shared_to?(sq_share_owner).should be_true
    end

    it 'SQ is NOT shared to another_user' do
      sq.shared_to?(sq_share_receiver).should be_false
    end

    it 'SQ has correct bound documents' do
      sq.documents.size.should == 5
      sq.documents.should include(doc1)
      sq.documents.should include(doc2)
      sq.documents.should include(doc3)
      sq.documents.should include(doc5)
      sq.documents.should include(doc6)
    end

  end


  context 'non-dynamic saved query share' do
    before do
      SavedQueryShare.share(sq_share_owner, sq_share_receiver, sq)
      sq.bind!
      sq.reload
    end

    it 'sq does not have dynamic shares' do
      sq.has_dynamic_shares?.should be_false
    end

    it 'does not change document accesses for sq_share_receiver' do
      doc3.shared_to?(sq_share_receiver).should be_true
      doc4.shared_to?(sq_share_receiver).should be_true
      doc5.shared_to?(sq_share_receiver).should be_true

      doc1.shared_to?(sq_share_receiver).should be_false
      doc2.shared_to?(sq_share_receiver).should be_false
      doc6.shared_to?(sq_share_receiver).should be_false
    end

  end


  context 'dynamic saved query share' do
    before do
      SavedQueryShare.share(sq_share_owner, sq_share_receiver, sq, dynamic: true)
      sq.bind!
    end

    it 'sq has dynamic shares' do
      sq.has_dynamic_shares?.should be_true
    end


    it 'shares doc1 and doc2 for sq_share_receiver' do
      doc1.shared_to?(sq_share_receiver).should be_true
      doc2.shared_to?(sq_share_receiver).should be_true
    end

    it 'the share_owner for shares of doc1 and doc2 for sq_share_receiver is sq_share_owner' do
      doc1.shared_to?(sq_share_receiver).share_owner.should == sq_share_owner
      doc2.shared_to?(sq_share_receiver).share_owner.should == sq_share_owner
    end

    it 'the shares of doc1 and doc2 for sq_share_receiver are forced by dynamic saved query' do
      doc1.shared_to?(sq_share_receiver).forced_by_dynamic_saved_query?.should be_true
      doc2.shared_to?(sq_share_receiver).forced_by_dynamic_saved_query?.should be_true
    end


    it 'does not change document accesses for sq_share_receiver' do
      doc3.shared_to?(sq_share_receiver).should be_true
      doc4.shared_to?(sq_share_receiver).should be_true
      doc5.shared_to?(sq_share_receiver).should be_true

      doc6.shared_to?(sq_share_receiver).should be_false
    end


    describe 'sq_share_receiver manually deletes (revokes share) some doc which was shared thanks to a dynamic SQ share' do

      before do

        Share.revoke(sq_share_receiver, doc1)

        sq.add_share_specific_document_exception_for(sq_share_receiver, doc1)

      end

      it 'SQ has a share specific doc exception for doc1 and sq_share_receiver' do
        sq.has_share_specific_document_exception_for?(sq_share_receiver, doc1).should be_true
      end


      it 'after the deletion doc1 is not shared to sq_share_receiver' do
        doc1.shared_to?(sq_share_receiver).should be_false
      end

      it 'doc1 is still not shared to sq_share_receiver even after SQ binding' do
        sq.bind!
        doc1.shared_to?(sq_share_receiver).should be_false
      end

    end


    describe 'dynamic saved query share is revoked' do

      before do
        SavedQueryShare.revoke(sq_share_receiver, sq, false)
      end

      it 'sq does not have dynamic shares anymore' do
        sq.has_dynamic_shares?.should be_false
      end

      it 'does not change document accesses for sq_share_receiver' do
        doc3.shared_to?(sq_share_receiver).should be_true
        doc4.shared_to?(sq_share_receiver).should be_true
        doc5.shared_to?(sq_share_receiver).should be_true

        doc6.shared_to?(sq_share_receiver).should be_false
      end

      it 'revokes shares to doc1 and doc2 for sq_share_receiver' do
        doc1.shared_to?(sq_share_receiver).should be_false
        doc2.shared_to?(sq_share_receiver).should be_false
      end
    end


    describe 'SQ with a dynamic saved query share is deleted' do

      before do
        sq.destroy_and_revoke_all_shares!(false)
      end

      it 'revokes shares to doc1 and doc2 for sq_share_receiver' do
        doc1.shared_to?(sq_share_receiver).should be_false
        doc2.shared_to?(sq_share_receiver).should be_false
      end
    end

    describe 'the owner of the SQ loses access to the libary' do

      before do
        sq_share_owner.employment_for(hp).destroy_and_cleanup!(false)
      end

      it 'saved query is no more' do
        ->(){
          sq.reload
        }.should raise_error(ActiveRecord::RecordNotFound)
      end

      it 'revokes shares to doc1 and doc2 for sq_share_receiver' do
        doc1.shared_to?(sq_share_receiver).should be_false
        doc2.shared_to?(sq_share_receiver).should be_false
      end
    end


    describe 'sq_share_owner loses access to doc 1 and doc 3' do

      before do
        Share.revoke(sq_share_owner, doc1)
        Share.revoke(sq_share_owner, doc3)
        sq.bind!
      end

      it 'sq_share_owner does not have access for doc1 and doc3' do
        doc1.shared_to?(sq_share_owner).should be_false
        doc3.shared_to?(sq_share_owner).should be_false
      end

      it 'doc3 stays shared with sq_share_receiver because this share existed before the dynamic SQ share' do
        doc3.shared_to?(sq_share_receiver).should be_true
      end

      it 'sq_share_receiver loses access to doc1 because this doc share was created by the dynamic SQ share and sq_share_owner lost access to it' do
        doc1.shared_to?(sq_share_receiver).should be_false
      end


      it 'does not change document accesses for sq_share_receiver for other documents doc2, doc4, doc5, doc6' do
        doc2.shared_to?(sq_share_receiver).should be_true

        doc4.shared_to?(sq_share_receiver).should be_true
        doc5.shared_to?(sq_share_receiver).should be_true

        doc6.shared_to?(sq_share_receiver).should be_false
      end

    end

    describe 'SavedQuery is modified' do

      before do
        sq.update!({ "public_name"=>"hhh" })
        sq.bind!
      end

      it 'SQ has just one bound document' do
        sq.documents.size.should == 1
        sq.documents.should include(doc4)
      end

      it 'sq_share_receiver loses access to doc1 and doc2  these doc shares were created by the dynamic SQ share and the SavedQuery does have these documents bound any longer' do
        doc1.shared_to?(sq_share_receiver).should be_false
        doc2.shared_to?(sq_share_receiver).should be_false
      end

      it 'doc 3 is still shared to sq_share_receiver' do
        doc3.shared_to?(sq_share_receiver).should be_true
        doc3.shared_to?(sq_share_receiver).forced_by_dynamic_saved_query?.should be_false
      end


      it 'doc 4 is still shared to sq_share_receiver' do
        doc4.shared_to?(sq_share_receiver).should be_true
        doc4.shared_to?(sq_share_receiver).forced_by_dynamic_saved_query?.should be_false
      end

      it 'doc 5 is still shared to sq_share_receiver' do
        doc5.shared_to?(sq_share_receiver).should be_true
        doc5.shared_to?(sq_share_receiver).forced_by_dynamic_saved_query?.should be_false
      end


    end


  end



end

# == Schema Information
#
# Table name: saved_query_shares
#
#  id                      :integer          not null, primary key
#  message                 :text
#  implicit                :boolean
#  saved_query_id          :integer
#  share_owner_id          :integer
#  user_id                 :integer
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#  last_accessed_at        :datetime
#  saved_query_category_id :integer
#  quick_access            :boolean
#

