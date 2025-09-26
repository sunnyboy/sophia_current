require 'spec_helper'

describe FileHandling::LocalThumbnailStorage do

  let!(:local_storage_root_relative){'spec/files/local_file_storage_spec/local_storage_root'}
  let!(:local_storage_root){File.join(Rails.root, local_storage_root_relative)}


  let!(:thumbnail_source_relative){'spec/files/local_file_storage_spec/thumbnail_source'}
  let!(:thumbnail_source){File.join(Rails.root, thumbnail_source_relative)}


  let(:thumbnail_paths_source){
    FileHandling::Fp::ThumbnailFilePaths.new(thumbnail_source_relative, 2, 'abc', 3, 'f2_cat.png').tap do |th|
      th.format = :f2
    end
  }

  let(:thumbnail_paths_source_with_url_unfriendly_character){
    FileHandling::Fp::ThumbnailFilePaths.new(thumbnail_source_relative, 2, 'abc', 3, 'f2_c#at.png').tap do |th|
      th.format = :f2
    end
  }


  before do
    FileHandling::LocalThumbnailStorage.root_directory = local_storage_root_relative

    `rm -rf \"#{local_storage_root}\" 2> /dev/null`
  end

  it 'creates its directory' do
    File.exists?(local_storage_root).should be_false
    FileHandling::LocalThumbnailStorage.new
    File.exists?(local_storage_root).should be_true
  end

  it 'source file exists' do
    File.exists?(thumbnail_paths_source.clone_without_secure_prefix.full_absolute_path).should be_true
  end

  it 'stores and deletes the file' do
    FileHandling::LocalThumbnailStorage.new.store(thumbnail_paths_source)

    File.exists?(File.join(local_storage_root, '2/abc/3/f2_cat.png')).should be_true

    FileHandling::LocalThumbnailStorage.new.delete(2)

    File.exists?(File.join(local_storage_root, '2/abc/3/f2_cat.png')).should be_false
  end

  it '#url_for' do
    FileHandling::LocalThumbnailStorage.new.url_for(thumbnail_paths_source).should == "/thumbnails/2/abc/3/f2_cat.png"
  end


  it '#url_for cgi escaping' do
    FileHandling::LocalThumbnailStorage.new.url_for(thumbnail_paths_source_with_url_unfriendly_character).should == "/thumbnails/2/abc/3/f2_c%23at.png"
  end


  after do
    `rm -rf \"#{local_storage_root}\" 2> /dev/null`
  end

end
