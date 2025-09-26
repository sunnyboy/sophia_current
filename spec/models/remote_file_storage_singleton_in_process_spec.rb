require 'spec_helper'

describe FileHandling::RemoteFileStorageSingletonInProcess do

  it "always returns the same object" do
    FileHandling::RemoteFileStorageSingletonInProcess.instance.object_id.should ==
      FileHandling::RemoteFileStorageSingletonInProcess.instance.object_id
  end

end
