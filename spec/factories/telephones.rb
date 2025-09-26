# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :telephone do
    tag "MyString"
    number "MyString"
    callable_id 1
    callable_type "MyString"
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

