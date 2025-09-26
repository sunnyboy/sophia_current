# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :payment do
    payment_type_id 1
    paid_on "2013-10-15"
    amount "9.99"
    note "MyString"
    document_id 1
  end
end

# == Schema Information
#
# Table name: payments
#
#  id              :integer          not null, primary key
#  payment_type_id :integer
#  paid_on         :date
#  amount          :decimal(8, 2)
#  note            :string(255)
#  document_id     :integer
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  contact_id      :integer
#

