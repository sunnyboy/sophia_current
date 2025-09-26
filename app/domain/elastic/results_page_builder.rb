module Elastic
  class ResultsPageBuilder
    def initialize(required_number, source)
      @required_number = required_number
      @filtered_results = []
      @source = source
      @all_raw_results_counter = 0
    end

    def run(&filter)
      while ! enough?
        get_more(filter)
      end
    end

    def get
      fragment = @filtered_results[0..(@required_number-1)]

      new_offset = if fragment[-1]
        idx_of_the_last_used_element = fragment[-1][1]
        idx_of_the_last_used_element + 1
      else
        @all_raw_results_counter
      end

      new_global_offset = @source.get_new_global_offset(new_offset)

      log "SEARCH: used results range: #{@source.original_offset} -> " +
        (new_global_offset.nil? ? '...' : (new_global_offset - 1).to_s)

      log nil

      [
        new_global_offset,
        fragment.map{|e, _idx| e}
      ]
    end

    protected

    def enough?
      if @source.source_depleted?
        log 'SEARCH: search source depleted'
        true
      elsif @filtered_results.size >= @required_number
        log 'SEARCH: required numbers of search results gathered'
        true
      end
    end

    def estimate_amount_to_get
      filtered_results_size = @filtered_results.size
      missing_results = @required_number - filtered_results_size

      to_get = if filtered_results_size == 0
        missing_results * 1.25
      else
        efficiency = filtered_results_size.to_f / @required_number
        missing_results.to_f / efficiency
      end.to_i + 10
    end

    def get_more(filter)
      to_get = estimate_amount_to_get

      total_results_number, next_chunk = @source.get(to_get)

      filtered_chunk = filter.call(next_chunk)

      log "SEARCH: raw results #{next_chunk.size} -> filtered results #{filtered_chunk.compact.size}"

      filtered_chunk = filtered_chunk.each_with_index.to_a.map{|element, idx| [element, idx + @all_raw_results_counter]}

      @all_raw_results_counter += next_chunk.size

      @filtered_results += filtered_chunk.reject{|element, _idx| element.nil?}
    end

    private

    def log(msg)
      if Rails.env.development?
        puts msg
      else
        Rails.logger.info msg
      end
    end
  end
end


__END__

require "./source_wrapper.rb"

class Elastic::Source
  def initialize
    @abc = (0..100).to_a
  end

  def get from_index, to_index
    [@abc.size, @abc[from_index..to_index]]
  end
end


source = Elastic::Source.new

PAGE = 20

new_offset = 0

4.times do
  puts " ====  offset  : #{new_offset}"
  source_wrapper = Elastic::SourceWrapper.new(source, new_offset)
  rpb = Elastic::ResultsPageBuilder.new(PAGE, source_wrapper)

  rpb.run do |results|
    results.map{|e| (e % 2) == 0 ? nil : e}
  end

  _new_offset, page = rpb.get

  p page

  if _new_offset.nil? # source depleted
    puts 'source depleted'
    break
  else
    new_offset = _new_offset
  end

end
