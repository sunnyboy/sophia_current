require 'spec_helper'

describe FileHandling::FileUrlCache do


  describe FileHandling::FileUrlCache::StoredUrl do

    let!(:stored_url){
      FileHandling::FileUrlCache::StoredUrl.new(
        'http://www.com',
        Time.zone.local(2014, 12, 30, 12, 59, 59)
      )
    }

    let!(:serialized){ stored_url.to_json }

    let!(:restored){ FileHandling::FileUrlCache::StoredUrl.from_json serialized }

    it 'has a correct url' do
      stored_url.url.should == 'http://www.com'
    end

    it 'has a correct expiry' do
      stored_url.expiry.should == Time.zone.local(2014, 12, 30, 12, 59, 59)
    end

    it 'is restored from json correctly' do
      restored.url.should == stored_url.url
      restored.expiry.should == stored_url.expiry
    end

    it 'is not expired too early' do
      def stored_url.current_time
        Time.zone.local(2010, 12, 30, 12, 59, 59)
      end
      stored_url.expired?.should be_false
    end

    it 'is expired when needed' do
      def stored_url.current_time
        Time.zone.local(2015, 12, 30, 12, 59, 59)
      end
      stored_url.expired?.should be_true
    end

  end

  let!(:cache){FileHandling::FileUrlCache.new}


  before do

    cache.delete_all

    FileHandling::FileUrlCache.redis_hash == 'sophia:url_cache_TEST'

    cache.store('key123', 'http://www.com', Time.zone.local(2024, 12, 30, 12, 59, 59))
    cache.store('key321', 'http://foo.com', Time.zone.local(2012, 12, 30, 12, 59, 59))
  end

  after do
    cache.delete('key123')
    cache.delete('key321')
  end


  it "has two urls" do
    cache.size.should == 2
  end


  it "can does not return non existant urls" do
    cache.get('i do not exist').should be_false
  end

  it "can does not return non existant urls" do
    cache.get('key123').should == 'http://www.com'
  end

  it 'is expired when needed' do
    cache.get('key321').should be_nil
    cache.size.should == 1
  end

end
