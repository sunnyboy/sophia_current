# encoding: utf-8
module NumericExtensions
  GIGA_SIZE = 1_073_741_824.0
  MEGA_SIZE = 1_048_576.0
  KILO_SIZE = 1024.0

  def readable_file_size(precision = 2)
    case
      when self == 1
        '1 Byte'
      when self < KILO_SIZE
        '%d Bytes' % size
      when self < MEGA_SIZE
        "%.#{precision}f KB" % (self / KILO_SIZE)
      when self < GIGA_SIZE
        "%.#{precision}f MB" % (self / MEGA_SIZE)
      else
        "%.#{precision}f GB" % (self / GIGA_SIZE)
      end
  end
end

module ActiveRecordExtension
  def to_dom_id
    self.class.to_s.underscore.gsub(/_/, '-') + '-' + id.to_i.to_s
  end
end

module StringExtensions
  def _(opts = nil)
    I18n.t(self, opts)
  end

  def __(opts = nil)
    '^' + self._(opts)
  end

  def valid_email?
    self =~ /^(|(([A-Za-z0-9]+_+)|([A-Za-z0-9]+\-+)|([A-Za-z0-9]+\.+)|([A-Za-z0-9]+\++))*[A-Za-z0-9]+@((\w+\-+)|(\w+\.))*\w{1,63}\.[a-zA-Z]{2,6})$/i
  end
end

module HashExtensions
  def reverse
    Hash[self.to_a.map { |k, v| [v, k] }]
  end
end

class String
  include StringExtensions
end

class Numeric
  include NumericExtensions
end

class Hash
  include HashExtensions
end

class ActiveRecord::Base
  include ActiveRecordExtension
end
