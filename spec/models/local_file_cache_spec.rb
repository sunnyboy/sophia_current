require 'spec_helper'

describe FileHandling::LocalFileCache do

  let!(:cache_root_relative){'spec/files/cache_root'}
  let!(:cache_root){File.join(Rails.root, cache_root_relative)}

  before do
    `rm -rf \"#{cache_root}\" 2> /dev/null`
  end

  it 'creates its directory' do
    File.exists?(cache_root).should be_false

    FileHandling::LocalFileCache.new(cache_root_relative)
    File.exists?(cache_root).should be_true
  end

  after do
    `rm -rf \"#{cache_root}\" 2> /dev/null`
  end


  describe '#remove_all_files_for_document_id' do

    before do
      @fc = FileHandling::LocalFileCache.new(cache_root_relative)
      `mkdir #{@fc.absolute_root}/1`
      `mkdir #{@fc.absolute_root}/1/1`
      `mkdir #{@fc.absolute_root}/1/2`
      `touch #{@fc.absolute_root}/1/1/file1`
      `touch #{@fc.absolute_root}/1/2/file2`
    end

    it 'cleans up all files of a document' do
      File.exists?("#{@fc.absolute_root}/1/1/file1").should be_true
      File.exists?("#{@fc.absolute_root}/1/2/file2").should be_true

      @fc.remove_all_files_for_document_id(1)

      File.exists?("#{@fc.absolute_root}/1/1/file1").should be_false
      File.exists?("#{@fc.absolute_root}/1/2/file2").should be_false
      File.exists?("#{@fc.absolute_root}/1/1").should be_false
      File.exists?("#{@fc.absolute_root}/1/2").should be_false
      File.exists?("#{@fc.absolute_root}/1").should be_false

    end

  end


  describe '#copy_new_tempfile' do

    let!(:tempfile){
      double('tempfile').tap do |t|
        t.stub(:path).and_return File.join(Rails.root, 'spec/files/43/1/cat.png')
        t.should_receive(:flush)
        t.should_receive(:close)

      end
    }

    let!(:out_path){File.join(Rails.root, cache_root_relative + 'out.png')}

    let!(:file_paths){
      double('file_paths').tap do |t|
        t.stub(:full_absolute_path).and_return(out_path)
        t.should_receive(:local_directories_containing_file).and_return([])
      end
    }

    before do
      `rm -rf \"#{out_path}\" 2> /dev/null`
    end

    it 'copies the tempfile' do
      File.exists?(out_path).should be_false
      FileHandling::LocalFileCache.new(cache_root_relative).copy_new_tempfile tempfile, file_paths
      File.exists?(out_path).should be_true
    end

    after do
      `rm -rf \"#{out_path}\" 2> /dev/null`
    end
  end
end
