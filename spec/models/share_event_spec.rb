require 'spec_helper'

describe RedisRepresentation::ShareEvent do

  describe "equality" do
    it 'works correctly' do
      a = RedisRepresentation::ShareEvent.new library: 1, file: 2, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 0, 1)
      b = RedisRepresentation::ShareEvent.new library: 1, file: 2, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 0, 1)
      a.should == b
    end

    it 'works correctly for different events' do
      a = RedisRepresentation::ShareEvent.new library: 1, file: 2, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 0, 2)
      b = RedisRepresentation::ShareEvent.new library: 1, file: 2, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 0, 1)
      a.should_not == b
    end

  end


  describe "to_json" do
    it 'works correctly' do
      a = RedisRepresentation::ShareEvent.new library: 1, file: 2, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 0, 2)
      json = a.to_json
      restored_from_json = RedisRepresentation::ShareEvent.from_json(json)
      restored_from_json.should == a
    end
  end

  describe "#same_user?" do
    it 'works correctly' do
      a = RedisRepresentation::ShareEvent.new library: 1, file: 2, user: 3, action_author: 4, action: :share,  timestamp: Time.zone.local(2012, 12, 12, 0, 0, 2)
      b = RedisRepresentation::ShareEvent.new library: 2, file: 3, user: 3, action_author: 4, action: :revoke, timestamp: Time.zone.local(2013, 12, 12, 0, 0, 2)
      a.same_user?(b).should be_true
    end

    it 'works correctly for different users' do
      a = RedisRepresentation::ShareEvent.new library: 1, file: 2, user: 3, action_author: 4, action: :share,  timestamp: Time.zone.local(2012, 12, 12, 0, 0, 2)
      b = RedisRepresentation::ShareEvent.new library: 2, file: 3, user: 4, action_author: 4, action: :revoke, timestamp: Time.zone.local(2013, 12, 12, 0, 0, 2)
      a.same_user?(b).should_not be_true
    end

  end

  describe "#same_user_same_file?" do
    it 'works correctly' do
      a = RedisRepresentation::ShareEvent.new library: 4, file: 3, user: 3, action_author: 4, action: :share,  timestamp: Time.zone.local(2012, 12, 12, 0, 0, 2)
      b = RedisRepresentation::ShareEvent.new library: 4, file: 3, user: 3, action_author: 5, action: :revoke, timestamp: Time.zone.local(2013, 12, 12, 0, 0, 2)
      a.same_user_same_file?(b).should be_true
    end
  end

  describe "#later_than?" do
    it 'works correctly' do
      a = RedisRepresentation::ShareEvent.new library: 1, file: 3, user: 3, action_author: 4, action: :share,  timestamp: Time.zone.local(2012, 12, 12, 0, 0, 2)
      b = RedisRepresentation::ShareEvent.new library: 2, file: 3, user: 3, action_author: 5, action: :revoke, timestamp: Time.zone.local(2013, 12, 12, 0, 0, 2)

      b.later_than?(a).should be_true
    end
  end

  describe "#reciprocally_canceling_each_other?" do
    it 'works correctly' do
      a = RedisRepresentation::ShareEvent.new library: 1, file: 3, user: 3, action_author: 4, action: :share,  timestamp: Time.zone.local(2012, 12, 12, 0, 0, 2), message: "salut"
      b = RedisRepresentation::ShareEvent.new library: 1, file: 3, user: 3, action_author: 5, action: :revoke, timestamp: Time.zone.local(2013, 12, 12, 0, 0, 2), message: "bye"

      a.reciprocally_canceling_each_other?(b).should be_true
      b.reciprocally_canceling_each_other?(a).should be_true
    end

    it 'works correctly for events which do not negate each other' do
      a = RedisRepresentation::ShareEvent.new library: 1, file: 3, user: 3, action_author: 4, action: :share,  timestamp: Time.zone.local(2012, 12, 12, 0, 0, 2), message: "salut"
      b = RedisRepresentation::ShareEvent.new library: 1, file: 3, user: 3, action_author: 5, action: :share, timestamp: Time.zone.local(2013, 12, 12, 0, 0, 2), message: "bye"

      a.reciprocally_canceling_each_other?(b).should be_false
      b.reciprocally_canceling_each_other?(a).should be_false
    end

  end


  describe "#makes_redundant?" do
    it 'works correctlyfor share events' do
      a = RedisRepresentation::ShareEvent.new library: 1, file: 3, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 0, 2), message: "salut"
      b = RedisRepresentation::ShareEvent.new library: 1, file: 3, user: 3, action_author: 5, action: :share, timestamp: Time.zone.local(2013, 12, 12, 0, 0, 2), message: "bye"

      a.makes_redundant?(b).should be_true
      b.makes_redundant?(a).should be_false
    end

    it 'works correctlyfor revoke events' do
      a = RedisRepresentation::ShareEvent.new library: 1, file: 3, user: 3, action_author: 4, action: :revoke, timestamp: Time.zone.local(2012, 12, 12, 0, 0, 2), message: "salut"
      b = RedisRepresentation::ShareEvent.new library: 1, file: 3, user: 3, action_author: 5, action: :revoke, timestamp: Time.zone.local(2013, 12, 12, 0, 0, 2), message: "bye"

      a.makes_redundant?(b).should be_true
      b.makes_redundant?(a).should be_false
    end


    it 'works correctly for events which do not make reduntant each other' do
      a = RedisRepresentation::ShareEvent.new library: 1, file: 3, user: 3, action_author: 4, action: :share,  timestamp: Time.zone.local(2012, 12, 12, 0, 0, 2), message: "salut"
      b = RedisRepresentation::ShareEvent.new library: 1, file: 3, user: 3, action_author: 5, action: :revoke, timestamp: Time.zone.local(2013, 12, 12, 0, 0, 2), message: "bye"

      a.makes_redundant?(b).should be_false
      b.makes_redundant?(a).should be_false
    end

  end


end

