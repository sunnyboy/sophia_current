require 'spec_helper'

describe RedisRepresentation::ShareEventUserQueueManager do

  let!(:queue_manager){
    RedisRepresentation::ShareEventUserQueueManager.new
  }

  let!(:event1){
    {library: 1, file: 2, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 0, 2)}
  }


  let!(:same_user_same_file_earlier){
    {library: 1, file: 2, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 11, 12, 0, 0, 3)}
  }


  let!(:same_user_another_file){
    {library: 1, file: 3, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 0, 5)}
  }


  let!(:event_canceling_event1){
    {library: 1, file: 2, user: 3, action_author: 4, action: :revoke, timestamp: Time.zone.local(2013, 12, 12, 0, 0, 2)}
  }


  let!(:another_user_another_file){
    {library: 1, file: 3, user: 1, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 3, 3, 1)}
  }


  before do
    SophiaRedis.connection.flushdb
  end


  after do
    SophiaRedis.connection.flushdb
  end

  it 'is empty' do
    queue_manager.number_of_queues.should == 0
  end


  describe 'processing queues' do

    before do
      queue_manager.add_event(library: 1, file: 2, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 1, 1))
      queue_manager.add_event(library: 1, file: 3, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 2, 2))
      queue_manager.add_event(library: 1, file: 4, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 3, 3))
      queue_manager.add_event(library: 1, file: 5, user: 3, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 4, 4))


      queue_manager.add_event(library: 1, file: 2, user: 4, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 1, 1))
      queue_manager.add_event(library: 1, file: 3, user: 4, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 2, 2))
      queue_manager.add_event(library: 1, file: 4, user: 4, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 3, 3))
      queue_manager.add_event(library: 1, file: 5, user: 4, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 7, 4))

      queue_manager.add_event(library: 1, file: 2, user: 5, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 1, 1))
      queue_manager.add_event(library: 1, file: 3, user: 5, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 2, 2))
      queue_manager.add_event(library: 1, file: 4, user: 5, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 3, 3))
      queue_manager.add_event(library: 1, file: 5, user: 5, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 9, 4))

    end

    describe 'delete_events_for_deleted_files_and_compact_queues!' do

      let!(:document_base_class_stub){
        double.tap do |st|
          st.stub(:find_by_id) do |id|
            id == 500 # all files are gone except for file 500
          end
        end
      }

      before do
        queue_manager.add_event(library: 1, file: 500, user: 5, action_author: 4, action: :share, timestamp: Time.zone.local(2012, 12, 12, 0, 9, 4))
      end

      it 'removes empty queues' do
        expect {
          queue_manager.delete_events_for_deleted_files_and_compact_queues!(document_base_class_stub)
        }.to change(queue_manager, :number_of_queues).from(3).to(1)
      end

      it 'returns the number of deleted events and queues' do

        events_deleted, queues_deleted = queue_manager.delete_events_for_deleted_files_and_compact_queues!(document_base_class_stub)
        events_deleted.should == 12
        queues_deleted.should ==  2

      end


    end


    describe '#keys_of_queues_inactive_for' do
      it 'return queues ready for the show' do
        queue_manager.keys_of_queues_inactive_for(2.minutes, Time.zone.local(2012, 12, 12, 0, 10, 4)).should == ["sophia:3", "sophia:4"]
      end
    end

    describe '#process_queue_of_user' do

      it 'does not return anything for a non-existant user'  do
        queue_manager.process_queue_of_user(999){ raise 'should not be called'}.should be_nil
      end

      it 'returns the queue and deletes it'  do

        queue_manager.last_event_timestamp_for_user(3).should_not be_nil
        number_of_queues = queue_manager.number_of_queues

        queue_manager.process_queue_of_user(3) do |q|
          q.should_not be_nil
          q.size.should == 4
        end

        queue_manager.last_event_timestamp_for_user(3).should be_nil

        queue_manager.number_of_queues.should == number_of_queues - 1
      end

    end

  end

  describe '#add_event' do

    it 'creates new queues and keeps correct timestamps' do
      queue_manager.add_event event1

      queue_manager.last_event_timestamp_for_user(event1[:user]).should == event1[:timestamp]

      queue_manager.add_event same_user_same_file_earlier

      queue_manager.last_event_timestamp_for_user(event1[:user]).should == event1[:timestamp]

      queue_manager.add_event same_user_another_file

      queue_manager.last_event_timestamp_for_user(event1[:user]).should == same_user_another_file[:timestamp]

      queue_manager.number_of_queues.should == 1
    end

    it 'creates queues for multiple users' do

      queue_manager.last_event_timestamp_for_user(event1[:user]).should be_nil
      queue_manager.last_event_timestamp_for_user(another_user_another_file[:user]).should be_nil

      queue_manager.add_event event1
      queue_manager.add_event another_user_another_file

      queue_manager.number_of_queues.should == 2

      queue_manager.last_event_timestamp_for_user(event1[:user]).should == event1[:timestamp]
      queue_manager.last_event_timestamp_for_user(another_user_another_file[:user]).should == another_user_another_file[:timestamp]
    end


    it 'removes empty queues' do
      queue_manager.add_event event1
      queue_manager.number_of_queues.should == 1

      queue_manager.add_event event_canceling_event1
      queue_manager.number_of_queues.should == 0

      queue_manager.last_event_timestamp_for_user(event1[:user]).should be_nil
    end



  end

end
