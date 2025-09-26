# encoding: utf-8
class Position < ActiveRecord::Base
  has_many :users, inverse_of: :position
end

# == Schema Information
#
# Table name: positions
#
#  id         :integer          not null, primary key
#  code       :string(255)
#  name       :string(255)
#  text       :text
#  note       :text
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
