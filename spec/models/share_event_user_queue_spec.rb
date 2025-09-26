require 'spec_helper'

describe RedisRepresentation::ShareEventUserQueue do

  let!(:event1){
    RedisRepresentation::ShareEvent.new library: 1, file: 2, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 0, 2)
  }


  let!(:same_user_same_file_earlier){
    RedisRepresentation::ShareEvent.new library: 1, file: 2, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 11, 12, 0, 0, 3)
  }


  let!(:same_user_same_file_later){
    RedisRepresentation::ShareEvent.new library: 1, file: 2, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2013, 12, 12, 0, 0, 3)
  }


  let!(:same_user_another_file){
    RedisRepresentation::ShareEvent.new library: 1, file: 3, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 0, 1)
  }


  let!(:event_canceling_event1){
    RedisRepresentation::ShareEvent.new library: 1, file: 2, user: 3, action_author: 4, action: :revoke, timestamp: Time.zone.local(2013, 12, 12, 0, 0, 2)
  }


  let!(:another_user_another_file){
    RedisRepresentation::ShareEvent.new library: 1, file: 3, user: 1, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 0, 1)
  }

  let!(:q){
    RedisRepresentation::ShareEventUserQueue.new(event1)
  }

  let!(:longer_queue){
    RedisRepresentation::ShareEventUserQueue.new(event1) << same_user_another_file << RedisRepresentation::ShareEvent.new(library: 1, file: 3, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 0, 1))
  }


  it 'is initialized for a certain user' do
    q.size.should == 1
    q.has_event_for_file?(event1[:file]).should be_true
  end

  describe '#<<' do
    it 'adds events for the same user' do
      q << same_user_another_file
      q.has_event_for_file?(same_user_another_file[:file]).should be_true
      q.size.should == 2
    end

    it 'raises an exception for events for the same user' do
      lambda {
        q << another_user_another_file
      }.should raise_error(RedisRepresentation::ShareEventUserQueue::WrongUserException)
    end

    it 'cancels an event for the same file if the actions are mutually exclusive' do
      q << same_user_another_file
      size_before = q.size
      q.has_event_for_file?(same_user_another_file[:file]).should be_true

      q << event_canceling_event1
      q.size.should == (size_before - 1)
      q.has_event_for_file?(event_canceling_event1[:file]).should_not be_true
    end

    it 'replaces an event for the same file if it happened earlier' do
      q << same_user_another_file
      size_before = q.size
      q.has_event_for_file?(same_user_another_file[:file]).should be_true


      q.event_for_file(same_user_same_file_earlier[:file]).should == event1

      q << same_user_same_file_earlier
      q.size.should == size_before
      q.has_event_for_file?(same_user_same_file_earlier[:file]).should be_true

      q.event_for_file(same_user_same_file_earlier[:file]).should == same_user_same_file_earlier

    end

    it 'does not replace an event for the same file if it happened later' do
      q << same_user_another_file
      size_before = q.size
      q.has_event_for_file?(same_user_another_file[:file]).should be_true


      q.event_for_file(same_user_same_file_later[:file]).should == event1

      q << same_user_same_file_later
      q.size.should == size_before
      q.has_event_for_file?(same_user_same_file_later[:file]).should be_true

      q.event_for_file(same_user_same_file_later[:file]).should == event1

    end


  end

  it 'is initialized for a certain user' do
    q.size.should == 1
    q.has_event_for_file?(event1[:file]).should be_true
  end

  describe '#to_json' do
    it 'works' do
      restored_queue = RedisRepresentation::ShareEventUserQueue.from_json(longer_queue.to_json)

      restored_queue.size.should == longer_queue.size

      (0..restored_queue.size).each do |idx|
        restored_queue[idx].should == longer_queue[idx]
      end
    end
  end



  describe '#delete_events_for_deleted_files!' do

    let!(:e1){RedisRepresentation::ShareEvent.new(library: 1, file: 2, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 0, 1))}
    let!(:e2){RedisRepresentation::ShareEvent.new(library: 1, file: 3, user: 3, action_author: 4, action: :revoke, timestamp: Time.zone.local(2012, 11, 12, 0, 0, 2))}
    let!(:e3){RedisRepresentation::ShareEvent.new(library: 1, file: 4, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 10, 12, 0, 0, 3))}
    let!(:e4){RedisRepresentation::ShareEvent.new(library: 1, file: 5, user: 3, action_author: 4, action: :revoke, timestamp: Time.zone.local(2012, 9, 12, 0, 0, 4))}

    let!(:simple_queue){
      RedisRepresentation::ShareEventUserQueue.new(e1) << e2 << e3 << e4
    }

    let!(:document_base_class_stub){
      double.tap do |st|
        st.stub(:find_by_id) do |id|
          [2,3,4].index id
        end
      end
    }

    let!(:document_base_class_stub_nothing_found){
      double.tap do |st|
        st.stub(:find_by_id) do
          nil
        end
      end
    }

    describe "compact!" do
      before do
        class ::RedisRepresentation::ShareEventUserQueue
          attr_reader :indexes_by_files, :q
        end
      end

      it 'updates the index and compacts the events one by one' do
        simple_queue[0][:file].should == 2
        simple_queue[1][:file].should == 3
        simple_queue[2][:file].should == 4
        simple_queue[3][:file].should == 5

        simple_queue.indexes_by_files[2].should == 0
        simple_queue.indexes_by_files[3].should == 1
        simple_queue.indexes_by_files[4].should == 2
        simple_queue.indexes_by_files[5].should == 3

        simple_queue.indexes_by_files.delete 3
        simple_queue.q[1] = nil

        simple_queue.compact!

        simple_queue.size.should == 3

        simple_queue[0][:file].should == 2
        simple_queue[1][:file].should == 4
        simple_queue[2][:file].should == 5
        simple_queue[3].should be_nil

        simple_queue.indexes_by_files[2].should == 0
        simple_queue.indexes_by_files[3].should be_nil
        simple_queue.indexes_by_files[4].should == 1
        simple_queue.indexes_by_files[5].should == 2

        simple_queue.indexes_by_files.delete 5
        simple_queue.q[2] = nil

        simple_queue.compact!

        simple_queue.size.should == 2

        simple_queue[0][:file].should == 2
        simple_queue[1][:file].should == 4
        simple_queue[2].should be_nil

        simple_queue.indexes_by_files[2].should == 0
        simple_queue.indexes_by_files[3].should be_nil
        simple_queue.indexes_by_files[4].should == 1
        simple_queue.indexes_by_files[5].should be_nil


        simple_queue.indexes_by_files.delete 2
        simple_queue.indexes_by_files.delete 4
        simple_queue.q[0] = nil
        simple_queue.q[1] = nil


        simple_queue.compact!

        simple_queue.empty?.should be_true
      end

    end

    it 'removes events for deleted files' do
      expect {
        simple_queue.delete_events_for_deleted_files!(document_base_class_stub)
      }.to change(simple_queue, :size).from(4).to(3)
    end

    it 'returns the number of deleted events' do
      simple_queue.delete_events_for_deleted_files!(document_base_class_stub).should == 1
    end


    it 'removes all events for all deleted files' do
      expect {
        simple_queue.delete_events_for_deleted_files!(document_base_class_stub_nothing_found)
      }.to change(simple_queue, :size).from(4).to(0)
    end

    it 'returns the number of deleted events (2)' do
      simple_queue.delete_events_for_deleted_files!(document_base_class_stub_nothing_found).should == 4
    end


    it 'is empty if all files are gone' do
      simple_queue.delete_events_for_deleted_files!(document_base_class_stub_nothing_found)
      simple_queue.size.should == 0
      simple_queue.empty?.should be_true
    end


  end



  describe '#iterators' do

    let!(:e1){RedisRepresentation::ShareEvent.new(library: 1, file: 2, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 0, 1))}
    let!(:e2){RedisRepresentation::ShareEvent.new(library: 1, file: 3, user: 3, action_author: 4, action: :revoke, timestamp: Time.zone.local(2012, 11, 12, 0, 0, 2))}
    let!(:e3){RedisRepresentation::ShareEvent.new(library: 1, file: 4, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 10, 12, 0, 0, 3))}
    let!(:e4){RedisRepresentation::ShareEvent.new(library: 1, file: 5, user: 3, action_author: 4, action: :revoke, timestamp: Time.zone.local(2012, 9, 12, 0, 0, 4))}

    let!(:simple_queue){
      RedisRepresentation::ShareEventUserQueue.new(e1) << e2 << e3 << e4
    }

    it 'iterates over all events' do

      simple_queue_enumerator = simple_queue.to_enum

      simple_queue_enumerator.next.should == e4
      simple_queue_enumerator.next.should == e3
      simple_queue_enumerator.next.should == e2
      simple_queue_enumerator.next.should == e1
    end


    it 'each_revoke iterates over all revokes' do

      simple_queue_enumerator = simple_queue.to_enum(:each_revoke)

      simple_queue_enumerator.next.should == e4
      simple_queue_enumerator.next.should == e2
    end


    it 'each_revoke iterates over all shares' do

      simple_queue_enumerator = simple_queue.to_enum(:each_share)

      simple_queue_enumerator.next.should == e3
      simple_queue_enumerator.next.should == e1
    end


  end

end

