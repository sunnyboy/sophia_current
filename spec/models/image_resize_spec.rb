require 'spec_helper'

describe FileHandling::ImageResize do

  let(:local_root){'spec/files'}

  let!(:image_paths){FileHandling::Fp::MasterFilePaths.new(local_root, 43, nil, 1, 'cat.png')}
  let!(:pdf_file){FileHandling::Fp::MasterFilePaths.new(local_root, 43, nil, 2, 'getting-good-with-git.pdf')}
  let!(:fake_or_corrupt_image){FileHandling::Fp::MasterFilePaths.new(local_root, 43, nil, 3, 'fake.jpg')}
  let!(:fake_or_corrupt_pdf){FileHandling::Fp::MasterFilePaths.new(local_root, 43, nil, 4, 'fake.pdf')}

  let!(:target){FileHandling::Fp::ThumbnailFilePaths.new(local_root, 43, nil, 4, 'TARGET')}

  before do
    FileHandling::FileProcessingAfterUpload.new(0).tap do |st|
      'spec/files'
    end


    `rm -f \"#{target.full_absolute_path}\" 2> /dev/null`

    target.format = :f2
  end

  after do
    `rm -f \"#{target.full_absolute_path}\" 2> /dev/null`
  end


  it 'source files exist' do
    File.exists?(image_paths.full_absolute_path).should be_true
    File.exists?(pdf_file.full_absolute_path).should be_true
    File.exists?(fake_or_corrupt_image.full_absolute_path).should be_true
    File.exists?(fake_or_corrupt_pdf.full_absolute_path).should be_true
  end


  describe '#resize' do
    it 'resizes an image' do
      File.exists?(target.full_absolute_path).should be_false
      FileHandling::ImageResize.resize(image_paths, target).should be_true
      File.exists?(target.full_absolute_path).should be_true
    end

    it 'does not resize a corrupt image' do
      File.exists?(target.full_absolute_path).should be_false
      FileHandling::ImageResize.resize(fake_or_corrupt_image, target).should be_false
      File.exists?(target.full_absolute_path).should be_false
    end
  end

  describe '#generate_image_of_the_first_page_of_a_pdf' do
    let!(:path_to_intermediate_file){File.join(Rails.root, 'spec/files/43/2/getting-good-with-git.pdf_pdf_.png')}

    before do
      `rm -f #{path_to_intermediate_file} 2> /dev/null`
    end

    it 'generates a png out of the first page of the pdf document' do
      File.exists?(path_to_intermediate_file).should be_false
      paths = FileHandling::ImageResize.generate_image_of_the_first_page_of_a_pdf(pdf_file)
      File.exists?(paths.full_absolute_path).should be_true
      paths.full_absolute_path.to_s.should == path_to_intermediate_file
    end

    after do
      `rm -f #{path_to_intermediate_file} 2> /dev/null`
    end

  end

  describe '#generate_all_thumbnails' do

    let!(:th1){File.join(Rails.root, '/spec/files/43/1/f2_cat.png')}
    let!(:th2){File.join(Rails.root, '/spec/files/43/1/f4_cat.png')}

    before do
      `rm -f #{th1} 2> /dev/null`
      `rm -f #{th2} 2> /dev/null`
    end


    it 'generates all thumbnails for an image' do
      res = []
      general_procedure_success = FileHandling::ImageResize.generate_all_thumbnails(image_paths) do |paths|
        paths.should be_a(FileHandling::Fp::ThumbnailFilePaths)
        res << paths.full_absolute_path
      end

      res.sort.should == [th1, th2].sort
    end

    after do
      `rm -f #{th1} 2> /dev/null`
      `rm -f #{th2} 2> /dev/null`
    end

  end


  describe '#generate_all_thumbnails with secure_prefix_for_its_thumbnails' do

    let!(:th1){File.join(Rails.root, '/spec/files/43/1/f2_cat.png')}
    let!(:th2){File.join(Rails.root, '/spec/files/43/1/f4_cat.png')}

    before do

      image_paths.secure_prefix_for_its_thumbnails = 'seKurePr3f1x'

      `rm -f #{th1} 2> /dev/null`
      `rm -f #{th2} 2> /dev/null`
    end


    it 'generates all thumbnails for an image in the correct place but returns paths with secure_prefix ' do
      res = []
      general_procedure_success = FileHandling::ImageResize.generate_all_thumbnails(image_paths) do |paths|
        paths.should be_a(FileHandling::Fp::ThumbnailFilePaths)
        res << paths
      end

      res.each{|result_paths| result_paths.with_secure_prefix?.should be_true}

      res.map(&:clone_without_secure_prefix).map(&:full_absolute_path).sort.should == [th1, th2].sort
    end

    after do
      `rm -f #{th1} 2> /dev/null`
      `rm -f #{th2} 2> /dev/null`
    end

  end


end
