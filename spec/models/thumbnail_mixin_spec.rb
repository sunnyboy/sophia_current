require 'spec_helper'

class FakeThumbnailable
  include ThumbnailMixin

  public :generate_thumbnail_key
  public :timehexdigest

  attr_accessor :thumbnail_key
  def id
    42
  end
end

describe ThumbnailMixin do

  let!(:fake_thumbnailable){FakeThumbnailable.new}

  before do
    ThumbnailMixin.path_in_app = 'spec/files/thumbnail_mixin/out'

    `rm -f spec/files/thumbnail_mixin/out/* 2> /dev/null`
  end

  it 'does not have a thumbnail in the beginning' do
    fake_thumbnailable.thumbnail_present?.should be_false
  end

  describe '#generate_thumbnail_key' do
    before do
      fake_thumbnailable.generate_thumbnail_key 'png'

    end

    it 'has the correct extension' do
      fake_thumbnailable.thumbnail_key.match(/\.png$/).should be_true
    end

    it 'starts with the name of the file and the extension' do
      fake_thumbnailable.thumbnail_key.match(/^fakethumbnailable_42_/).should be_true
    end

    describe '#web_path' do
      it 'contains correct thumbnail_key' do
        rel = 'spec/files/thumbnail_mixin/out/' + fake_thumbnailable.thumbnail_key
        fake_thumbnailable.web_path.should == rel
      end

      it 'contains correct thumbnail_key when used with a format' do
        rel = 'spec/files/thumbnail_mixin/out/' + 'f3' + fake_thumbnailable.thumbnail_key
        fake_thumbnailable.web_path(:f3).should == rel
      end

    end


    describe '#absolute_path' do
      it 'contains correct relative path' do
        rel = 'spec/files/thumbnail_mixin/out/' + fake_thumbnailable.thumbnail_key
        rel_length = rel.length
        fake_thumbnailable.absolute_path[(rel_length * -1)..-1].should == rel
      end

      it 'contains correct relative path when used with a format' do
        rel = 'spec/files/thumbnail_mixin/out/' + 'f3' + fake_thumbnailable.thumbnail_key
        rel_length = rel.length
        fake_thumbnailable.absolute_path(:f3)[(rel_length * -1)..-1].should == rel
      end


    end


  end

  describe '#update_thumbnail' do
    before do
      fake_thumbnailable.update_thumbnail File.join(Rails.root, 'spec/files/thumbnail_mixin/in/cat'), 'cat.png'
    end

    it 'thumbnail is now present'  do
      fake_thumbnailable.thumbnail_present?.should be_true
    end

    it 'should copy the file'  do
      File.exists?(fake_thumbnailable.absolute_path).should be_true
    end

    it 'has the correct extension' do
      fake_thumbnailable.thumbnail_key.match(/\.png$/).should be_true
    end

    it 'starts with the name of the file and the extension' do
      fake_thumbnailable.thumbnail_key.match(/^fakethumbnailable_42_/).should be_true
    end

    describe '#clear_thumbnails' do
      before do
        @file_path_before_deletion = fake_thumbnailable.absolute_path
        fake_thumbnailable.clear_thumbnails
      end

      it 'deletes the thumbnail'  do
        fake_thumbnailable.thumbnail_present?.should be_false
        File.exists?(@file_path_before_deletion).should be_false
      end
    end
  end


end
