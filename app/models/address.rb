# encoding: utf-8
class Address < ActiveRecord::Base
  TAGS = [:home, :work]

  belongs_to :locatable, polymorphic: true

  validates :street, :number, :place, :postcode, :country, presence: true
  validates :locatable_id,   presence: true
  validates :locatable_type, presence: true

  def self.tag_select
    TAGS.map { |f| ["address.tag.#{f}"._, f] }
  end
end

# == Schema Information
#
# Table name: addresses
#
#  id             :integer          not null, primary key
#  tag            :string(255)
#  street         :string(255)
#  number         :string(255)
#  postcode       :string(255)
#  place          :string(255)
#  country        :string(255)
#  locatable_id   :integer
#  locatable_type :string(255)
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
