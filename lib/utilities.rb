# encoding: utf-8
module Utilities
  class << self
    def as_money(val, render_nil_as_zero = false)
      if render_nil_as_zero || !val.nil?
        val = 0 if val.nil?
        sprintf '%.02f', val
      end
    end
  end
end

module BetterDateParsing
  def self.parse(str, sep = '-')
    str = str.strip
    date = if (chunks = str.split(sep)) &&
              chunks.size == 3 &&
              chunks.all? { |ch| ch =~ /^\d{1,2}$/ } &&
              (chunks = chunks.map(&:to_i)) &&
              chunks[1] < 13 &&
              chunks[0] < 32
      begin
        Date.new(2000 + chunks[2], chunks[1], chunks[0])
      rescue ArgumentError
        nil
      end
    else
      begin
        Date.parse(str)
      rescue ArgumentError
        nil
      end
    end

    if block_given?
      yield date if date
    else
      date
    end
  end
end

module SecretySecret
  class << self
    def generate_code(length)
      Digest::SHA1.hexdigest("--some-salt--#{Time.zone.now}--#{rand(1000)}")[0..(length - 1)]
    end
  end
end
