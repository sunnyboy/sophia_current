# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :payment_type do
    name "MyString"
    library_id 1
  end
end

# == Schema Information
#
# Table name: payment_types
#
#  id         :integer          not null, primary key
#  name       :string(255)
#  library_id :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#

