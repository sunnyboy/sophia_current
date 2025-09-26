require 'spec_helper'

describe BetterDateParsing do

  it 'parses ambiguous dates with the year being the last chunk' do
    BetterDateParsing.parse('5-12-13') do |date|
      date.should == Date.new(2013, 12, 5)
    end
  end


  it 'in all other cases falls back to Date.parse' do
    BetterDateParsing.parse('5-12-2013') do |date|
      date.should == Date.new(2013, 12, 5)
    end


    BetterDateParsing.parse('2005-12-13') do |date|
      date.should == Date.new(2005, 12, 13)
    end
  end

  it 'does not crash when given an invalid date' do
    BetterDateParsing.parse('2') do |date|
      raise "should not be called"
    end
  end

  it 'does not crash when given date which does not exist' do
    BetterDateParsing.parse('29-02-2') do |date|
      raise "should not be called"
    end
  end



end
