require 'spec_helper'

describe FileHandling::RemoteFileStorage do


  let(:url_https){'https://sophia.air.production.s3.amazonaws.com/37/1/corporis.pdf?123'}
  let(:url_http){'http://sophia.air.production.s3.amazonaws.com/37/1/corporis.pdf?123'}

  let(:url_out){'https://s3.amazonaws.com/sophia.air.production/37/1/corporis.pdf?123'}

  # This code is not used for now
  # it "transform URLs to ssl friendly scheme" do
  #   FileHandling::RemoteFileStorage.use_s3_emulation = false
  #   FileHandling::RemoteFileStorage.bucket_name      = 'sophia.air.production'

  #   FileHandling::RemoteFileStorage.transfrom_url_to_ssl_friendly_scheme(url_https).should == url_out

  #   FileHandling::RemoteFileStorage.transfrom_url_to_ssl_friendly_scheme(url_http).should == url_http
  # end

end
