# encoding: utf-8
class Telephone < ActiveRecord::Base
  TAGS = [:home, :work, :mobile, :fax]

  belongs_to :callable, polymorphic: true

  validates :number, presence: true
  validates :callable_id,   presence: true
  validates :callable_type, presence: true

  def self.tag_select
    TAGS.map { |f| ["telephone.tag.#{f}"._, f] }
  end
end

# == Schema Information
#
# Table name: telephones
#
#  id            :integer          not null, primary key
#  tag           :string(255)
#  number        :string(255)
#  callable_id   :integer
#  callable_type :string(255)
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#
