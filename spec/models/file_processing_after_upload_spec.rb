require 'spec_helper'

describe FileHandling::FileProcessingAfterUpload do

  let!(:doc){ FactoryGirl.create(:image_document) }

  let!(:file_storage){
    double('file_storage').tap do |st|

      st.stub(:store){@call_counter ||= 0; @call_counter += 1}
      st.stub(:call_counter){@call_counter}
    end
  }

  let!(:file_processing_after_upload){
    FileHandling::FileProcessingAfterUpload.new(0).tap do |st|
      st.stub(:remote_thumbnail_storage){ file_storage}
    end
  }

  let!(:cache_root){'spec/files/file_processing_after_upload_spec'}
  let!(:cache_root_absolute){File.join(Rails.root, cache_root)}

  let!(:th1){File.join(cache_root_absolute + '/1/1/f2_filename.png')}
  let!(:th2){File.join(cache_root_absolute + '/1/1/f4_filename.png')}


  describe '#file_processing_after_upload' do
    before do

      ::FILE_CACHE_RELATIVE_APPLICATION_LOCAL_ROOT[:local] = cache_root

      class ::FileHandling::FileProcessingAfterUpload
        public :file_processing_after_upload
      end

      `mkdir #{File.join(cache_root_absolute + '/1')} 2> /dev/null`
      `mkdir #{File.join(cache_root_absolute + '/1/1')} 2> /dev/null`

      `cp #{File.join(cache_root_absolute + '/filename.png')} #{File.join(cache_root_absolute + '/1/1/filename.png')}`
    end

    it 'processes the file' do

      File.exists?(th1).should be_false
      File.exists?(th2).should be_false

      file_processing_after_upload.file_processing_after_upload(doc){
        # just before the deletion they exist
        File.exists?(th1).should be_true
        File.exists?(th2).should be_true
      }.should be_true

      # we delete the local cache after the processing
      File.exists?(th1).should be_false
      File.exists?(th2).should be_false

      # But the main file is still there
      File.exists?(
        doc.file_paths_for_master_file_in_local_file_cache.full_absolute_path
      ).should be_true

      doc.thumbnail_status.should be_a(Hash)

      doc.thumbnail_status[:f2].should be_a(Time)
      doc.thumbnail_status[:f4].should be_a(Time)

      file_storage.call_counter.should > 0

    end

    after do
      `rm "#{th1}" 2> /dev/null`
      `rm "#{th2}" 2> /dev/null`
      `rm "#{doc.file_paths_for_master_file_in_local_file_cache.full_absolute_path}" 2> /dev/null`
    end

  end

end
