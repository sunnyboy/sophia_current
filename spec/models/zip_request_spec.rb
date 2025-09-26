require 'spec_helper'

describe ZipRequest do

  it { should belong_to(:library)}
  it { should belong_to(:recipient)}
  it { should have_many(:zip_request_download_files)}

  let!(:document){FactoryGirl.create(:document_with_remote_thumbnails)}

  let!(:wice){FactoryGirl.create(:library, :name => 'some_company', :code => 'cvcv')}

  let!(:user){
    FactoryGirl.create(:apple_user).tap{|u|
      u.assign_to_library(wice, :reader)
    }
  }


  let!(:ad_hoc_user){
    FactoryGirl.create(:another_user, ad_hoc: true).tap{|u|
      u.assign_to_library(wice, :reader)
    }
  }


  let!(:superadmin){
    FactoryGirl.create(:ibm_user, super_admin: true)
  }

  context 'preliminary validations' do

    describe 'as an ad hoc reader' do
      it 'allowed_for, positive' do
        response, role, limit = ZipRequest.allowed_for(ad_hoc_user, wice, 90 * 1024 * 1024)

        response.should be_true
        role.should == :ad_hoc
        limit.should == 100
      end

      it 'allowed_for, negative' do
        response, role, limit = ZipRequest.allowed_for(ad_hoc_user, wice, 110 * 1024 * 1024)

        response.should be_false
        role.should == :ad_hoc
        limit.should == 100
      end
    end


    describe 'as a reader' do
      it 'allowed_for, positive' do
        response, role, limit = ZipRequest.allowed_for(user, wice, 90 * 1024 * 1024)

        response.should be_true
        role.should == :reader
        limit.should == 100
      end

      it 'allowed_for, negative' do
        response, role, limit = ZipRequest.allowed_for(user, wice, 110 * 1024 * 1024)

        response.should be_false
        role.should == :reader
        limit.should == 100
      end
    end


    describe 'as an author' do
      before do
        emp = user.employment_for(wice)
        emp.change_role! :editor
        user.reload
      end

      it 'allowed_for, positive' do
        response, role, limit = ZipRequest.allowed_for(user, wice, 190 * 1024 * 1024)

        response.should be_true
        role.should == :editor
        limit.should == 200
      end

      it 'allowed_for, negative' do
        response, role, limit = ZipRequest.allowed_for(user, wice, 210 * 1024 * 1024)

        response.should be_false
        role.should == :editor
        limit.should == 200
      end
    end


    describe 'as an admin' do
      before do
        emp = user.employment_for(wice)
        emp.change_role! :admin
        user.reload
      end

      it 'allowed_for, positive' do
        response, role, limit = ZipRequest.allowed_for(user, wice, 490 * 1024 * 1024)

        response.should be_true
        role.should == :admin
        limit.should == 5120
      end

      it 'allowed_for, negative' do
        response, role, limit = ZipRequest.allowed_for(user, wice, 5 * 1024 * 1024 * 1024)

        response.should be_false
        role.should == :admin
        limit.should == 5120
      end
    end


    describe 'as a superadmin' do

      it 'allowed_for, positive' do
        response, role, limit = ZipRequest.allowed_for(superadmin, wice, 490 * 1024 * 1024)

        response.should be_true
        role.should == :super_admin
        limit.should == nil
      end

      it 'allowed_for, always positive' do
        response, role, limit = ZipRequest.allowed_for(superadmin, wice, 2000 * 1024 * 1024)

        response.should be_true
        role.should == :super_admin
        limit.should == nil
      end
    end

  end


  context 'hash_string_for_ids_or_versions' do
    it 'is different for different ids' do
      ZipRequest.hash_string_for_ids_or_versions([1,2,3]).should_not ==
        ZipRequest.hash_string_for_ids_or_versions([1,2,3,3])
    end

    it 'is the same for the same ids' do
      ZipRequest.hash_string_for_ids_or_versions([1,2,3]).should ==
        ZipRequest.hash_string_for_ids_or_versions([3,2,1])
    end
  end

  it '#save_and_start_processing' do
    request = ZipRequest.save_and_start_processing(user, [1,2,3,4,5], wice)

    request.ids.size.should == 5
    request.zip_request_download_files.count.should == 0
    request.library.should == wice
    request.recipient.should == user

    request.ids_hash = Digest::MD5.hexdigest([1,2,3,4,5].join(' '))

    request.all_downloaded?.should be_false
  end

  it '#initialize_and_plan_downloading' do
    request = ZipRequest.save_and_start_processing(user, [11111,11112,11113,11114,11115], wice)

    ZipRequest.initialize_and_plan_downloading request.id

    request.reload

    request.zip_request_download_files.count.should == 0 # ids are not found so it is 0

    request.all_downloaded?.should be_false
  end



  # it 'ZipRequestDownloadFile#download' do
  #   request = ZipRequest.save_and_start_processing(user, [document.id], wice)

  #   ZipRequest.initialize_and_plan_downloading request.id

  #   request.reload

  #   one_download = request.zip_request_download_files[0]

  #   ZipRequestDownloadFile.download one_download.id

  # end


end

# == Schema Information
#
# Table name: zip_requests
#
#  id                    :integer          not null, primary key
#  library_id            :integer
#  recipient_id          :integer
#  ids                   :text(2147483647)
#  _hash                 :string(255)
#  finalizing_started_at :datetime
#  finished_at           :datetime
#  email_sent_at         :datetime
#  failed                :boolean
#  created_at            :datetime         not null
#  updated_at            :datetime         not null
#  size                  :integer
#  ids_hash              :string(255)
#  versions_hash         :string(255)
#  last_downloaded_at    :datetime
#  deleted_at            :datetime
#
