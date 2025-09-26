require 'spec_helper'

describe FileHandling::Fp::ThumbnailFilePaths do

  let!(:image_paths){
    FileHandling::Fp::ThumbnailFilePaths[43, 1, 'some other file.png']
  }

  before do
    image_paths.format = :f1
  end

  it 'has a format' do
    image_paths.format.should == :f1
  end

  it 'is just a FileHandling::Fp::FilePaths' do
    image_paths.is_a?(FileHandling::Fp::FilePaths)
  end

  let!(:pdf_paths_with_secure_path){
    FileHandling::Fp::ThumbnailFilePaths.new('foo', 42, 'abc', 4, 'file.pdf').tap do |th|
      th.format = :f2
    end
  }

  it 'is cloned without secure_prefix' do
    pdf_paths_with_secure_path.clone_without_secure_prefix.file_specific_path_fragment.should  == '42/4/file.pdf'
  end

  it 'is cloned with format' do
    pdf_paths_with_secure_path.clone_without_secure_prefix.format.should  == :f2
  end


end

