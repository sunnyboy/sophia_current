require 'spec_helper'

describe FileHandling::Fp::FilePaths do

  let!(:pdf_paths){
    FileHandling::Fp::FilePaths.new('foo', 42, nil, 4, 'file.pdf')
  }

  let!(:image_paths){
    FileHandling::Fp::FilePaths.new('foo', 43, nil, 1, 'some other file.png')
  }

  let!(:pdf_paths_with_secure_path){
    FileHandling::Fp::FilePaths.new('foo', 42, 'abc', 4, 'file.pdf')
  }

  let!(:image_paths_with_secure_path){
    FileHandling::Fp::FilePaths.new('foo', 43, 'xyz', 1, 'some other file.png')
  }

  let!(:text_paths){
    FileHandling::Fp::FilePaths.new('foo', 44, nil, 3, 'some file.txt')
  }


  describe '#local_directories_containing_file' do
    it 'of text_paths are correct' do
      text_paths.local_directories_containing_file.sort.should == [
        File.join(text_paths.absolute_root, '44'),
        File.join(text_paths.absolute_root, '44', '3')
      ].sort
    end

    it 'of pdf_paths are correct' do
      pdf_paths.local_directories_containing_file.sort.should == [
        File.join(pdf_paths.absolute_root, '42'),
        File.join(pdf_paths.absolute_root, '42', '4')
      ].sort
    end

    it 'of pdf_paths_with_secure_path are correct' do
      pdf_paths_with_secure_path.local_directories_containing_file.sort.should == [
        File.join(pdf_paths_with_secure_path.absolute_root, '42'),
        File.join(pdf_paths_with_secure_path.absolute_root, '42', 'abc'),
        File.join(pdf_paths_with_secure_path.absolute_root, '42', 'abc', '4')
      ].sort
    end

    it 'of image_paths_with_secure_path are correct' do
      image_paths_with_secure_path.local_directories_containing_file.sort.should == [
        File.join(image_paths_with_secure_path.absolute_root, '43'),
        File.join(image_paths_with_secure_path.absolute_root, '43', 'xyz'),
        File.join(image_paths_with_secure_path.absolute_root, '43', 'xyz', '1')
      ].sort
    end


  end

  describe '#absolute_path_root_for_all_files_of_one_document' do
    it 'of text_paths is correct' do
      text_paths.absolute_path_root_for_all_files_of_one_document.should ==
        File.join(text_paths.absolute_root, '44')
    end
  end


  describe 'local_root_without_rails' do

    it 'is correct for pdf_paths_with_secure_path' do
      pdf_paths_with_secure_path.absolute_root.should == File.join(Rails.root, 'foo')
    end


    it 'is correct for pdf_paths' do
      pdf_paths.absolute_root.should == File.join(Rails.root, 'foo')
    end

  end

  describe 'as_a_simple_tuple' do
    it 'returns the original file id, version, filename as strings' do
      pdf_paths.as_a_simple_tuple.should == ['42', '4', 'file.pdf']
      image_paths.as_a_simple_tuple.should == ['43', '1', 'some other file.png']
      text_paths.as_a_simple_tuple.should == ['44', '3', 'some file.txt']

      image_paths_with_secure_path.as_a_simple_tuple.should == ['43', 'xyz', '1', 'some other file.png']
      pdf_paths_with_secure_path.as_a_simple_tuple.should == ['42', 'abc', '4', 'file.pdf']

    end
  end


  describe 'thumbnailable?' do
    it 'returns true for thumbnailable files' do
      image_paths.thumbnailable?.should be_true
      pdf_paths.thumbnailable?.should be_true
    end
    it 'returns false for non thumbnailable files' do
      text_paths.thumbnailable?.should be_false
    end
  end


  describe 'image?' do
    it 'returns true for images' do
      image_paths.image?.should be_true
    end
    it 'returns false for non images files' do
      pdf_paths.image?.should be_false
      text_paths.image?.should be_false
    end
  end


  describe 'pdf?' do
    it 'returns true for pdf files' do
      pdf_paths.pdf?.should be_true
    end
    it 'returns false for non pdf files' do
      image_paths.pdf?.should be_false
      text_paths.pdf?.should be_false
    end
  end

  describe 'file_specific_path_fragment' do
    it 'is correct' do
      pdf_paths.file_specific_path_fragment.should    == '42/4/file.pdf'
      image_paths.file_specific_path_fragment.should  == '43/1/some other file.png'
      text_paths.file_specific_path_fragment.should   == '44/3/some file.txt'

      pdf_paths_with_secure_path.file_specific_path_fragment.should   == '42/abc/4/file.pdf'
      image_paths_with_secure_path.file_specific_path_fragment.should   == '43/xyz/1/some other file.png'
    end
  end


  describe 'file_specific_path_fragment' do
    it 'is correct' do
      pdf_paths_with_secure_path.clone_without_secure_prefix.file_specific_path_fragment.should   == '42/4/file.pdf'
      image_paths_with_secure_path.clone_without_secure_prefix.file_specific_path_fragment.should   == '43/1/some other file.png'
    end
  end


end
