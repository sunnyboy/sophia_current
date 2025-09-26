#!/usr/local/opt/rbenv/shims/ruby

input = "
19:00 => 19:10
"
#

require "date"

now = Time.now

NORM = 20 # hours

# puts now

all_minutes = input.split("\n").map do |line|
  if line =~ /(\d\d):(\d\d) => (\d\d):(\d\d)/
    h1 = $1
    m1 = $2

    h2 = $3
    m2 = $4

    from = Time.utc(now.year, now.month, now.day, h1.to_i, m1.to_i)
    to   = Time.utc(now.year, now.month, now.day, h2.to_i, m2.to_i)

    # puts from
    # puts to

    minutes = (to - from).to_i / 60

    # p minutes
    minutes
  else
    0
  end
end.inject(0){|a, b| a + b}

hours, minutes = all_minutes.divmod 60


left_hours, left_minutes = (60 * NORM - all_minutes).divmod 60

# left_hours, left_minutes = (all_minutes - (60 * 8)).divmod 60

rate = 425.to_f / 8

sum = (all_minutes.to_f / 60 * rate)
# sum = (all_minutes.to_f / 60 * rate).to_i

puts "Worked: #{hours}h #{minutes}m €#{sum}"
puts "Left:   #{left_hours}h #{left_minutes}m"


