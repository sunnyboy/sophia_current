class Elastic::SourceWrapper
  attr_reader :original_offset

  def initialize(source, offset = 0)
    @offset = offset
    @original_offset = @offset
    @source = source
  end

  def get_new_global_offset(new_local_offset)
    next_global_offset = @original_offset + new_local_offset

    source_depleted? ? nil : next_global_offset
  end

  def source_depleted?
    if @total_results
      @offset > @total_results
    end
  end

  def get(how_many)
    log "SEARCH: request #{@offset} -> (#{how_many}) ->  #{@offset + how_many - 1}"

    @total_results, results = @source.get(@offset, how_many)

    @offset += how_many

    [@total_results, results]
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
