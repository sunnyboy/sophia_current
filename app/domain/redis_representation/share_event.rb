class RedisRepresentation::ShareEvent < Hash
  FIELDS = [:library, :file, :user, :action_author, :action, :timestamp, :message]

  attr_reader *FIELDS

  def same_user?(another)
    self[:user] == another[:user]
  end

  def same_user_same_file?(another)
    same_user?(another) &&  self[:library] == another[:library] &&  self[:file] == another[:file]
  end

  def later_than?(another)
    self[:timestamp] >= another[:timestamp]
  end

  def reciprocally_canceling_each_other?(another)
    same_user_same_file?(another) && self[:action] != another[:action]
  end

  def makes_redundant?(another)
    same_user_same_file?(another) && self[:action] == another[:action] && another.later_than?(self)
  end

  def ==(another)
    if another.is_a? RedisRepresentation::ShareEvent
      FIELDS.each do |f|
        return false unless self[f] == another[f]
      end
      true
    else
      false
    end
  end

  def self.from_json(json)
    opts = ActiveSupport::JSON.decode(json)
    FIELDS.each do |f|
      f_str = f.to_s
      opts[f] = opts[f_str]
      opts.delete f_str
    end
    opts[:timestamp] = Time.zone.parse opts[:timestamp]
    self.new opts
  end

  def initialize(opts)
    FIELDS.each do |f|
      if f != :message && opts[f].blank?
        raise "missing field #{f}"
      end
      if f == :timestamp
        if ! opts[f].is_a?(Time) && ! opts[f].is_a?(DateTime)
          raise 'timestamp should be a Time or a DateTime, and here it is '
        end
      elsif f == :action
        opts[f] = opts[f].intern if opts[f].is_a?(String)
        if opts[f] != :revoke && opts[f] != :share
          raise "#{f} should be :share or :revoke"
        end
      elsif f != :message
        if opts[f].is_a?(String)
          opts[f] = opts[f].to_i
        end
        unless opts[f].is_a?(Fixnum)
          raise "#{f} should be an integer!"
        end
      end
      self[f] = opts[f]
    end
  end

  # accessors loading AR instances

  def library
    @library ||= Library.find_by_id(self[:library])
  end

  def file
    @file ||= DocumentBase.find_by_id(self[:file])
  end

  def user
    @user ||= User.find_by_id(self[:user])
  end

  def action_author
    @action_author ||= User.find_by_id(self[:action_author])
  end

  def inspect
    %([#{library.try(:name)}] #{self[:timestamp].to_s(:db)} "#{file.try(:name)}" ) + (self[:action] == :share ? '=> ' : '!!! ') + user.try(:name).to_s
  end
end
# == Schema Information
#
# Table name: addresses
#
#  id             :integer(4)      not null, primary key
#  tag            :string(255)
#  street         :string(255)
#  number         :string(255)
#  postcode       :string(255)
#  place          :string(255)
#  country        :string(255)
#  locatable_id   :integer(4)
#  locatable_type :string(255)
#  created_at     :datetime        not null
#  updated_at     :datetime        not null
#
