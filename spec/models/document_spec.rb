require 'spec_helper'

describe Document do

  it { should have_one(:file_content)}

  it { should have_many(:shares)}
  it { should have_many(:shared_to_users)}

  it { should have_many(:document_versions)}
  it { should have_many(:payments)}
  it { should have_many(:document_amounts)}
  it { should belong_to(:author)}
  it { should belong_to(:library)}

  it { should have_and_belong_to_many(:projects)}
  it { should belong_to(:category)}
  it { should have_and_belong_to_many(:senders)}
  it { should have_and_belong_to_many(:recipients)}

  it { should have_many(:deletion_requests)}

  it { should have_many(:document_source_links)}
  it { should have_many(:document_target_links)}

  it { should have_many(:linked_target_documents)}
  it { should have_many(:linked_source_documents)}


  before do
    DocumentFile.send :public, :all_paths_stored_remotely_of_all_versions_as_strings
  end


  describe 'document with remote thumbnails' do


    let!(:document_with_remote_thumbnails){FactoryGirl.create(:document_with_remote_thumbnails)}

    it 'has EUR as currency' do
      document_with_remote_thumbnails.currency.should == 'EUR'
    end

    it 'has no local thumbnails' do
      document_with_remote_thumbnails.local_thumbnails.should be_nil
    end


    it 'has more than one remotely stored file' do
      document_with_remote_thumbnails.produce_all_paths_stored_remotely.size.should be > 1

      document_with_remote_thumbnails.all_paths_stored_remotely_of_all_versions_as_strings.size.should be > 1
    end
  end


  describe 'document with local thumbnails' do


    let!(:document_with_local_thumbnails){FactoryGirl.create(:document_with_local_thumbnails)}

    it 'has local thumbnails' do
      document_with_local_thumbnails.local_thumbnails.should_not be_nil
    end


    it 'has only one remotely stored file' do
      document_with_local_thumbnails.produce_all_paths_stored_remotely.size.should == 1



      document_with_local_thumbnails.all_paths_stored_remotely_of_all_versions_as_strings.size.should == 1
    end
  end

  describe '#save' do

    let!(:tempfile){
      double('tempfile')
    }

    let!(:user){
      FactoryGirl.create(:user)
    }

    let!(:library){
      FactoryGirl.create(:library)
    }


    let!(:user_employment){
      FactoryGirl.create(:employment)
    }


    let!(:doc){
      DocumentFile.new(
        :name         => 'filename.doc',
        :size         => 666,
        :content_type => 'application/ms-word',
        :author       => user,
        :library      => library,
        :tempfile     => tempfile,
        :imported_at  => Time.zone.now
      )
    }

    before do
      tempfile.stub(:flush)
      tempfile.stub(:close)
      tempfile.stub(:path).and_return File.join(Rails.root, 'Gemfile')
      user.stub(:employment_for).and_return user_employment
      user_employment.stub(:share_to_users).and_return([])
      user_employment.stub(:auto_group_sharings).and_return([])
    end

    it 'public name should equal filename without the extension' do
      doc.save!
      doc.name.sub(/\.doc$/, '').should == doc.public_name
    end

    it 'should upload to server and start from version 1' do
      doc.save.should be_true

      doc.should be_an_instance_of(DocumentFile)

      doc.version.should == 1
    end

    it 'should set the author of the document' do
      doc.save!

      doc.author.should == user
    end

    it 'should create an implicit share' do
      doc.save!

      share = doc.shared_to?(user)
      share.should be_true
      share.auto_user_sharing.should be_false
      share.implicit.should be_true
    end

    context 'with predefined users and groups to automatically share to' do

    # TO DO: return!!!
      let!(:auto_shared_user_1){ FactoryGirl.create(:auto_shared_user_1) }
      let!(:auto_shared_user_2){ FactoryGirl.create(:auto_shared_user_2) }
      let!(:auto_shared_user_3){ FactoryGirl.create(:auto_shared_user_3) }
      let!(:auto_shared_user_4){ FactoryGirl.create(:auto_shared_user_4) }
      let!(:auto_shared_user_5){ FactoryGirl.create(:auto_shared_user_5) }

      let!(:auto_group_sharing) {
        FactoryGirl.create(:auto_group_sharing)
      }

      let!(:auto_shared_group){ auto_group_sharing.group }

      let!(:initial_users_of_auto_shared_group){
        auto_shared_group.users.clone.tap do |_users|
          _users.each do |u|
            u.stub(:employment_for).and_return user_employment
          end
        end
      }


      before do
        [auto_shared_user_1, auto_shared_user_2, auto_shared_user_3,
          auto_shared_user_4, auto_shared_user_5].each do |u|
            u.stub(:employment_for).and_return user_employment
        end

        user_employment.stub(:share_to_users).and_return([auto_shared_user_1, auto_shared_user_2])

        user_employment.stub(:auto_group_sharings).and_return([auto_group_sharing])

        doc.save!
      end

      it 'automatically shares to users of predefined groups' do
        initial_users_of_auto_shared_group.each do |group_user|
          doc.shared_to?(group_user).should be_true
        end
      end

      it 'automatically shares to predefined users' do
        doc.shared_to?(auto_shared_user_1).should be_true
        doc.shared_to?(auto_shared_user_2).should be_true
      end

      it 'automatic shares have a special flag' do
        doc.shared_to?(auto_shared_user_1).auto_user_sharing.should be_true
        doc.shared_to?(auto_shared_user_2).auto_user_sharing.should be_true
      end


      it 'does not automatically share to other users' do
        doc.shared_to?(auto_shared_user_3).should be_false
        doc.shared_to?(auto_shared_user_4).should be_false
        doc.shared_to?(auto_shared_user_5).should be_false
      end


      context 'when the group is no longer in the settings of the user' do
        it '#revoke_access_for_related_shares removes related shares' do
          initial_users_of_auto_shared_group.each do |group_user|
            doc.shared_to?(group_user).should be_true
          end

          auto_group_sharing.revoke_access_for_related_shares
          auto_group_sharing.destroy

          initial_users_of_auto_shared_group.each do |group_user|
            doc.shared_to?(group_user).should be_false
          end
        end
      end

      context 'once the group is deleted' do

        it 'related shares are removed' do
          initial_users_of_auto_shared_group.each do |group_user|
            doc.shared_to?(group_user).should be_true
          end

          auto_shared_group.destroy

          initial_users_of_auto_shared_group.each do |group_user|
            doc.shared_to?(group_user).should be_false
          end
        end
      end


      context 'once a new user is added to the group' do

        let!(:new_user_for_group){FactoryGirl.create(:new_user_for_group)}

        before do
          new_user_for_group.stub(:employment_for).and_return user_employment
        end

        it 'a share is created for the new user' do

          auto_shared_group.check_new_or_deleted_users do
            auto_shared_group.users << new_user_for_group
          end

          doc.shared_to?(new_user_for_group).should be_true

          initial_users_of_auto_shared_group.each do |group_user|
            doc.shared_to?(group_user).should be_true
          end
        end
      end

      context 'once a user is deleted from a group' do

        let!(:deleted_user){initial_users_of_auto_shared_group[0]}
        let!(:remaining_users){initial_users_of_auto_shared_group[1..-1]}

        it 'a share is revoked for that  user' do

          auto_shared_group.check_new_or_deleted_users do
            auto_shared_group.users = remaining_users
          end

          doc.shared_to?(deleted_user).should be_false

          remaining_users.each do |group_user|
            doc.shared_to?(group_user).should be_true
          end
        end
      end


    end

  end

  describe '#replace_with' do

    let!(:doc){FactoryGirl.create(:document)}

    let!(:old_version){
      doc.version
    }

    let!(:incremented_version){
      doc.version + 1
    }

    let!(:new_name){'new_name.bin'}

    let!(:tempfile){
      double('tempfile').tap do |tempfile|
        tempfile.stub(:length) {888}
        tempfile.stub(:flush)
        tempfile.stub(:close)
        tempfile.stub(:path).and_return File.join(Rails.root, 'Gemfile')
      end
    }

    it "increments the version number" do
      expect {
        doc.replace_with(tempfile, new_name, 'application/octet-stream')
      }.to change(doc, :version).from(old_version).to(incremented_version)
    end

    it "creates a different import date" do
      imported_at = doc.imported_at
      doc.replace_with(tempfile, new_name, 'application/octet-stream')
      doc.reload
      doc.imported_at.should_not == imported_at
    end


    it "updates the name" do
      expect {
        doc.replace_with(tempfile, new_name, 'application/octet-stream')
      }.to change(doc, :name).to(new_name)
    end

    it "updates the size" do
      expect {
        doc.replace_with(tempfile, new_name, 'application/octet-stream')
      }.to change(doc, :size).to(888)
    end

  end


  describe 'upgrade_to_document!' do

    let!(:doc){FactoryGirl.create(:image_file)}

    it "changes the type from DocumentFile to Document" do
      expect {
        doc.upgrade_to_document!
      }.to change(doc, :type).from('DocumentFile').to('Document')
    end

  end


  describe 'upgrade_to_document_if_needed!' do

    let!(:doc){FactoryGirl.create(:image_file)}

    it "does not changes the type  DocumentFile to Document if there are no Document properties" do
      expect {
        doc.upgrade_to_document_if_needed!
      }.to_not change(doc, :type).from('DocumentFile').to('Document')
    end


    it "changes the type  DocumentFile to Document if there is a Document date" do
      expect {
        doc.document_date = Date.new(2012, 10, 10)
        doc.upgrade_to_document_if_needed!
      }.to change(doc, :type).from('DocumentFile').to('Document')
    end

    it "changes the type  DocumentFile to Document if there is a project" do
      expect {
        doc.projects << FactoryGirl.create(:project)
        doc.upgrade_to_document_if_needed!
      }.to change(doc, :type).from('DocumentFile').to('Document')
    end
  end

  describe 'save' do

    let!(:doc){FactoryGirl.create(:image_file)}

    it "does not change the type  DocumentFile to Document if there are no Document properties" do
      expect {
        doc.tag_list = "t1, t2, t3"
        doc.save
      }.to_not change(doc, :type).from('DocumentFile').to('Document')
    end


    it "changes the type  DocumentFile to Document if there is a Document date" do
      expect {
        doc.document_date = Date.new(2012, 10, 10)
        doc.save
      }.to change(doc, :type).from('DocumentFile').to('Document')
    end

  end


  describe 'shared_to?' do

    let!(:document_of_a_library){FactoryGirl.create(:document_of_a_library)}
    let!(:user){FactoryGirl.create(:user)}

    let!(:ibm_user){
      FactoryGirl.create(:ibm_user).tap do |u|
        u.stub(:employment_for){double(:employment)}
      end
    }

    it "returns false for users not belonging to the library of the document" do
      document_of_a_library.shared_to?(user).should be_false
    end

    it "returns false for users belonging to the library of the document but without a share" do
      document_of_a_library.shared_to?(ibm_user).should be_false
    end
  end


end

# == Schema Information
#
# Table name: documents
#
#  id                                :integer          not null, primary key
#  name                              :string(255)
#  size                              :integer
#  content_type                      :string(255)
#  author_id                         :integer
#  library_id                        :integer
#  created_at                        :datetime         not null
#  updated_at                        :datetime         not null
#  category_id                       :integer
#  document_date                     :date
#  version                           :integer
#  type                              :string(255)
#  public                            :boolean          default(TRUE)
#  currency                          :string(255)
#  public_name                       :string(255)
#  uploaded_to_remote_storage_at     :datetime
#  thumbnail_status                  :string(255)
#  time_hours                        :integer
#  time_minutes                      :integer
#  delivery_date                     :date
#  reference                         :string(255)
#  booking_reference                 :string(255)
#  local_thumbnails                  :boolean
#  local_secure_path_prefix          :string(255)
#  imported_at                       :datetime
#  booked                            :boolean
#  dropbox_link                      :string(255)
#  total_payment_date_amount         :decimal(10, 2)
#  total_amount_brutto               :decimal(10, 2)
#  total_amount_netto                :decimal(10, 2)
#  secret_access_code                :string(255)
#  paid                              :integer
#  filled                            :integer
#  last_indexed_at                   :datetime
#  processing_finished_at            :datetime
#  body_of_document_indexed          :boolean
#  bookable                          :boolean
#  explicit_deletion_request_present :boolean
#  move_deletion_request_present     :boolean
#
