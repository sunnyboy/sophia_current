require 'spec_helper'

describe Event do

  it { should belong_to(:library)}
  it { should belong_to(:subject)}
  it { should belong_to(:_object)}
  it { should belong_to(:recipient)}
  it { should belong_to(:cause)}

  let!(:document){FactoryGirl.create(:document)}

  let!(:image_document){FactoryGirl.create(:image_file)}


  let!(:library){FactoryGirl.create(:library)}

  let!(:user){FactoryGirl.create(:user)}

  let!(:ibm_user){FactoryGirl.create(:ibm_user)}

  describe 'register' do

    let!(:event){
      Event.register library, 'an-action',
        subject:   user,
        _object:   document,
        recipient: ibm_user,
        cause:     image_document
    }

    it 'processes subject data correctly' do
      event.subject.should == user
      event.subject_type_copy.should == 'User'
      event.subject_description.should == "Alexandre The Great alexandre@macedonia.mk"
    end

    it 'processes object data correctly' do
      event._object.should == document
      event._object_type_copy.should == 'Document'
      event._object_description.should == "filename.doc/filename.doc application/ms-word Version 1"
    end

    it 'processes recipient data correctly' do
      event.recipient.should == ibm_user
      event.recipient_type_copy.should == 'User'
      event.recipient_description.should == "IBM user user alexandre1@macedonia.mk"
    end


    it 'processes cause data correctly' do
      event.cause.should == image_document
      event.cause_type_copy.should == 'DocumentFile'
      event.cause_description.should == "filename2.png/filename2.png image/png Version 1"
    end


  end

end

# == Schema Information
#
# Table name: events
#
#  id                    :integer          not null, primary key
#  created_at            :datetime
#  action                :string(255)
#  library_id            :integer
#  library_name          :string(255)
#  subject_type          :string(255)
#  subject_id            :integer
#  subject_type_copy     :string(255)
#  subject_description   :string(255)
#  _object_type          :string(255)
#  _object_id            :integer
#  _object_type_copy     :string(255)
#  _object_description   :string(255)
#  recipient_type        :string(255)
#  recipient_id          :integer
#  recipient_type_copy   :string(255)
#  recipient_description :string(255)
#  cause_type            :string(255)
#  cause_id              :integer
#  cause_type_copy       :string(255)
#  cause_description     :string(255)
#

