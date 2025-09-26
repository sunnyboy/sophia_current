# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :address do
    street "MyString"
    number "MyString"
    postcode "MyString"
    place "MyString"
    country "MyString"
    locatable_id 1
    locatable_type "MyString"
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

