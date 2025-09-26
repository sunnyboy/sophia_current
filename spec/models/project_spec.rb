require 'spec_helper'

describe Project do

  it { should belong_to(:library)}


  let!(:document){FactoryGirl.create(:document)}

  let!(:project1){
    FactoryGirl.create(:project)
  }

  let!(:project2){  FactoryGirl.create(:project_a) }

  before  do
    document.set_projects  [project1]
    dp = document.documents_projects[0]
    dp.document_amount_id = 42
    dp.save!
    document.reload
  end


  it 'has just one documents_projects_added_by_document_amount' do
    document.documents_projects_added_by_document_amount.size.should == 1
  end

  it 'has 0 documents_projects_added_by_user' do
    document.documents_projects_added_by_user.size.should == 0
  end


  it 'has just one project' do
    document.projects.size.should == 1
  end

  it 'has just one projects_added_by_document_amount' do
    document.projects_added_by_document_amount.size.should == 1
  end

  it 'has 0 projects_added_by_user' do
    document.projects_added_by_user.size.should == 0
  end


  it 'has just one documents_project' do
    document.documents_projects.size.should == 1
  end



  describe 'adding a project added by the user' do
    before do
      document.set_projects [project2]
      document.reload
    end

    it 'has just two projects' do
      document.projects.size.should == 2
    end

    it 'has just one projects_added_by_document_amount' do
      document.projects_added_by_document_amount.size.should == 1
    end

    it 'has 1 projects_added_by_user' do
      document.projects_added_by_user.size.should == 1
    end


    it 'has two one documents_project' do
      document.documents_projects.size.should == 2
    end


    it 'has just one documents_projects_added_by_document_amount' do
      document.documents_projects_added_by_document_amount.size.should == 1
    end

    it 'has 1 documents_projects_added_by_user' do
      document.documents_projects_added_by_user.size.should == 1
    end



    describe 'after trying to remove all projects via #set_projects' do
      before do
        document.set_projects []
        document.reload
      end

      it 'still has just one project' do
        document.projects.size.should == 1
      end

      it 'still has one projects_added_by_document_amount' do
        document.projects_added_by_document_amount.size.should == 1
      end

      it 'projects_added_by_user have been removed' do
        document.projects_added_by_user.size.should == 0
      end


      it 'still has just one documents_project' do
        document.documents_projects.size.should == 1
      end


      it 'still has one documents_projects_added_by_document_amount' do
        document.documents_projects_added_by_document_amount.size.should == 1
      end

      it 'documents_projects_added_by_user has been removed' do
        document.documents_projects_added_by_user.size.should == 0
      end
    end
  end
end



# == Schema Information
#
# Table name: projects
#
#  id             :integer          not null, primary key
#  name           :string(255)
#  library_id     :integer
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  code           :string(255)
#  description    :string(255)
#  note           :text
#  contact_id     :integer
#  deleted_at     :datetime
#  legacy_id      :string(255)
#  document_count :integer          default(0)
#
