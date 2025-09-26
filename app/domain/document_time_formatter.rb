module DocumentTimeFormatter
  class << self
    def parse(str)
      if str =~ /^\s*(\d\d)\s*:\s*(\d\d)\s*$$/
        [Regexp.last_match(1), Regexp.last_match(2)]
      end
    end

    def to_s(doc)
      if ! doc.time_hours.nil? && ! doc.time_minutes.nil?
        format_one_value(doc.time_hours || 0) + ':' + format_one_value(doc.time_minutes || 0)
      end
    end

    def format_one_value(val)
      sprintf '%02d', val
    end

    def format(list)
      list.map{|h| [format_one_value(h), h] }
    end

    def hours
      @hours ||=  format((0..23).to_a)
    end

    def minutes
      @minutes ||=  format((0..11).to_a.map{|x| x * 5})
    end
  end
end
