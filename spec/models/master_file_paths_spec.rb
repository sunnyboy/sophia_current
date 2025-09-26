require 'spec_helper'

describe FileHandling::Fp::MasterFilePaths do
  let!(:master_paths_pdf){FileHandling::Fp::MasterFilePaths[37,2,"foo.pdf"]}
  let!(:master_paths_png){FileHandling::Fp::MasterFilePaths[37,2,"foo.png"]}

  let!(:master_paths_pdf_with_local_thumbnails){
    FileHandling::Fp::MasterFilePaths[37,2,"foo.pdf"].tap{|mfp|
      mfp.secure_prefix_for_its_thumbnails = 'abc'
    }
  }
  let!(:master_paths_png_with_local_thumbnails){
    FileHandling::Fp::MasterFilePaths[37,2,"foo.png"].tap{|mfp|
      mfp.secure_prefix_for_its_thumbnails = 'xyz'
    }
  }


  let!(:master_paths_txt){FileHandling::Fp::MasterFilePaths[37,2,"foo.txt"]}

  it 'is just a FileHandling::Fp::FilePaths' do
    master_paths_txt.is_a?(FileHandling::Fp::FilePaths)
  end


  describe '#thumbnail_paths_for_intermediate_png_of_the_first_page_out_of_a_pdf' do
    it 'returns correct thumbnail_paths for a pdf' do
      thumbnail_paths = master_paths_pdf.thumbnail_paths_for_intermediate_png_of_the_first_page_out_of_a_pdf
      thumbnail_paths.class.should == FileHandling::Fp::ThumbnailFilePaths
      thumbnail_paths.file_specific_path_fragment.should == '37/2/foo.pdf_pdf_.png'
    end
  end


  describe '#thumbnail_paths_for_format' do
    it 'master_paths_pdf returns correct thumbnail_paths for a pdf' do
      thumbnail_paths = master_paths_pdf.thumbnail_paths_for_format(:f2)
      thumbnail_paths.class.should == FileHandling::Fp::ThumbnailFilePaths
      thumbnail_paths.file_specific_path_fragment.should == '37/2/f2_foo.pdf.png'
      thumbnail_paths.format.should == :f2
    end

    it 'master_paths_pdf_with_local_thumbnails returns correct thumbnail_paths for a pdf' do
      thumbnail_paths = master_paths_pdf_with_local_thumbnails.thumbnail_paths_for_format(:f2)
      thumbnail_paths.class.should == FileHandling::Fp::ThumbnailFilePaths
      thumbnail_paths.file_specific_path_fragment.should == '37/abc/2/f2_foo.pdf.png'
      thumbnail_paths.format.should == :f2
    end

  end

  describe '#all_thumbnail_paths_for_file_paths  ' do
    it 'master_paths_pdf returns all thumbnail paths' do
      th_paths = master_paths_pdf.all_thumbnail_paths_for_file_paths
      th_paths.size.should == 2

      th_paths.map(&:file_specific_path_fragment).sort.should == ["37/2/f2_foo.pdf.png", "37/2/f4_foo.pdf.png"].sort
    end

    it 'master_paths_pdf_with_local_thumbnails returns all thumbnail paths' do
      th_paths = master_paths_pdf_with_local_thumbnails.all_thumbnail_paths_for_file_paths
      th_paths.size.should == 2

      th_paths.map(&:file_specific_path_fragment).sort.should == ["37/abc/2/f2_foo.pdf.png", "37/abc/2/f4_foo.pdf.png"].sort
    end


    it 'does not returns any thumbnail paths for a non thumbnailable file' do
      th_paths = master_paths_txt.all_thumbnail_paths_for_file_paths
      th_paths.size.should == 0
    end

  end



  describe '#self_and_all_thumbnail_paths  ' do
    it 'master_paths_pdf returns all thumbnail paths and itself' do
      th_paths = master_paths_pdf.self_and_all_thumbnail_paths
      th_paths.size.should == 3

      th_paths.map(&:file_specific_path_fragment).sort.should == [
        "37/2/foo.pdf",
        "37/2/f2_foo.pdf.png",
        "37/2/f4_foo.pdf.png"].sort
    end


    it 'master_paths_pdf_with_local_thumbnails returns all thumbnail paths and itself' do
      th_paths = master_paths_pdf_with_local_thumbnails.self_and_all_thumbnail_paths
      th_paths.size.should == 3

      th_paths.map(&:file_specific_path_fragment).sort.should == [
        "37/2/foo.pdf",
        "37/abc/2/f2_foo.pdf.png",
        "37/abc/2/f4_foo.pdf.png"].sort
    end

    it 'does not returns any thumbnail paths for a non thumbnailable file, only itself' do
      th_paths = master_paths_txt.self_and_all_thumbnail_paths
      th_paths.size.should == 1

      th_paths[0].file_specific_path_fragment.should == "37/2/foo.txt"
    end
  end


end
