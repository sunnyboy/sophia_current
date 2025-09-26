require 'spec_helper'

describe FileHandling::ImageResizeConfiguration do

  it "has :f2" do
    FileHandling::ImageResizeConfiguration::FORMATS[:f2].should be_true
  end

  it "has :f4" do
    FileHandling::ImageResizeConfiguration::FORMATS[:f4].should be_true
  end


  describe '#format_count' do
    it "should have 2 formats" do
      FileHandling::ImageResizeConfiguration.format_count.should == 2
    end
  end

end
