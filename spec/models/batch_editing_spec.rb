require 'spec_helper'

describe "Miscellaneous batch editing" do

  it 'process_tags_from_form' do

    tags_to_delete, tags_to_add = TagBatchEditingTools.process_tags_from_form '  tag3 , tag4 , TAG1, -TAG8 , - TAG2 , '

    tags_to_delete.should == ["tag8", "tag2"]
    tags_to_add.should == ["tag3", "tag4", "TAG1"]

  end

  it 'process_tags_from_form with empty input' do

    TagBatchEditingTools.process_tags_from_form('   ').should be_nil
    TagBatchEditingTools.process_tags_from_form(nil).should be_nil

  end



  describe 'calculate_new_tags_for_document' do

    it 'only adding to an empty list' do

      existing_tag_set_as_objects = []

      tags_to_delete = []
      tags_to_add = ["tag3", "tag4", "TAG1"]

      new_tag_set = TagBatchEditingTools.calculate_new_tags_for_document(existing_tag_set_as_objects, tags_to_delete, tags_to_add)

      new_tag_set.should == ["tag3", "tag4", "TAG1"]
    end

    it 'adding non-uniq tags' do

      existing_tag_set_as_objects = ["tag3", "tAg4", "tAG1"]

      tags_to_delete = []
      tags_to_add = ["tag3", "tag4", "TAG1"]

      new_tag_set = TagBatchEditingTools.calculate_new_tags_for_document(existing_tag_set_as_objects, tags_to_delete, tags_to_add)

      new_tag_set.should == ["tag3", "tAg4", "tAG1"]
    end


    it 'adding new tags' do

      existing_tag_set_as_objects = ["tag3"]

      tags_to_delete = []
      tags_to_add = ["tag3", "tag4", "TAG1"]

      new_tag_set = TagBatchEditingTools.calculate_new_tags_for_document(existing_tag_set_as_objects, tags_to_delete, tags_to_add)

      new_tag_set.should == ["tag3", "tag4", "TAG1"]
    end


    it 'deleting tags' do

      existing_tag_set_as_objects = ["tag3", 'TAG4', 'TAG1']

      tags_to_delete = ["tag4", "tag1"]
      tags_to_add = []

      new_tag_set = TagBatchEditingTools.calculate_new_tags_for_document(existing_tag_set_as_objects, tags_to_delete, tags_to_add)

      new_tag_set.should == ["tag3"]
    end



    it 'deleting and adding' do

      existing_tag_set_as_objects = %w(tag1 tag2 tag3)

      tags_to_delete = ["tag3", "tag2"]
      tags_to_add = ["tag10", "tag11"]

      new_tag_set = TagBatchEditingTools.calculate_new_tags_for_document(existing_tag_set_as_objects, tags_to_delete, tags_to_add)

      new_tag_set.should == ["tag1", "tag10", "tag11"]
    end

    it 'deletion takes precedence over addition' do

      existing_tag_set_as_objects = %w(tag1 tag2 tag3)

      tags_to_delete = ["tag3", "tag2"]
      tags_to_add = ["tag10", "tag11", 'tag3']

      new_tag_set = TagBatchEditingTools.calculate_new_tags_for_document(existing_tag_set_as_objects, tags_to_delete, tags_to_add)

      new_tag_set.should == ["tag1", "tag10", "tag11"]
    end


  end




end

# == Schema Information
#
# Table name: categories
#
#  id          :integer          not null, primary key
#  name        :string(255)
#  library_id  :integer
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  code        :string(255)
#  description :string(255)
#  note        :text
#  deleted_at  :datetime
#

