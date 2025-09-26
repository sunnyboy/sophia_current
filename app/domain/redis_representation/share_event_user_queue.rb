class RedisRepresentation::ShareEventUserQueue
  class WrongUserException < Exception # RedisRepresentation::ShareEventUserQueue::WrongUserException
  end

  attr_reader :user

  def user_ar
    @user_ar ||= User.find_by_id(@user)
  end

  def initialize(event)
    @user = event[:user]

    @q = [event]

    @indexes_by_files = {event[:file] => 0}
  end

  def compact!
    while nil_index = @q.rindex(nil)
      unless nil_index + 1 == @q.size
        (nil_index + 1).upto(@q.size - 1) do |from|
          to = from - 1
          @q[to], @q[from] = @q[from], nil
          @indexes_by_files[@q[to][:file]] = to
        end
      end
      @q.pop
    end
  end

  def [](idx)
    @q[idx]
  end

  def each
    @q.sort{|a, b| a[:timestamp] <=> b[:timestamp]}.each do |e|
      yield e
    end
  end

  def each_revoke
    each do |e|
      yield e if e[:action] == :revoke
    end
  end

  def all_revokes
    to_enum(:each_revoke).to_a
  end

  def inspect
    (all_shares + all_revokes).map(&:inspect).join("\n")
  end

  def each_share
    each do |e|
      yield e if e[:action] == :share
    end
  end

  def all_shares
    to_enum(:each_share).to_a
  end

  def has_event_for_file?(file)
    @indexes_by_files.key? file
  end

  def event_for_file(file)
    @q[@indexes_by_files[file]]
  end

  def empty?
    size == 0
  end

  def size
    @q.size
  end

  def to_json
    @q.map(&:to_json).to_json
  end

  def self.from_json(json)
    events = ActiveSupport::JSON.decode(json).map{|event_json| RedisRepresentation::ShareEvent.from_json(event_json)}
    if events.empty?
      raise 'Trying to restore an empty queue'
    end
    self.new(events.shift).tap do |q|
      events.each{|e| q << e}
    end
  end

  def << (event)
    if event[:user] != user
      raise WrongUserException.new("Cannot add event for user #{event[:user]} to the queue for user #{user}")
    end

    if index_of_event_for_the_same_file = @indexes_by_files[event[:file]]
      if @q[index_of_event_for_the_same_file].reciprocally_canceling_each_other?(event)

        @indexes_by_files.delete event[:file]

        @q[index_of_event_for_the_same_file] = nil

        compact!

      elsif event.makes_redundant?(@q[index_of_event_for_the_same_file])

        @q[index_of_event_for_the_same_file] = event

      elsif @q[index_of_event_for_the_same_file].makes_redundant?(event)

        # ignore for now

      else
        raise "cannot reduce 2 events for the same user and the same file to one, wtf: #{event.to_json} #{@q[index_of_event_for_the_same_file].to_json}"
      end

    else
      @q << event
      @indexes_by_files[event[:file]] = @q.size - 1
    end

    self
  end

  def delete_events_for_deleted_files!(ar = DocumentBase)
    events_to_delete = []
    @indexes_by_files.each do |file_id, index_of_event|
      unless ar.find_by_id(file_id)
        events_to_delete << [file_id, index_of_event]
      end
    end

    unless events_to_delete.empty?
      file_ids = events_to_delete.map{|e| e[0]}
      Rails.logger.info(
        "Sidekiq: ShareEventUserQueue for user #{user} is self compacting itself: files have disappeared: #{file_ids.inspect}")

      events_to_delete.each do |file_id, index_of_event|
        @q[index_of_event] = nil
        @indexes_by_files.delete file_id
      end

      compact!
    end
    events_to_delete.size
  end
end
