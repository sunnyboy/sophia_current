# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :document_amount do
    amount "9.99"
    vat 1
    netto "9.99"
    project_id 1
    description "MyString"
    note "MyString"
    document_id 1
  end
end

# == Schema Information
#
# Table name: document_amounts
#
#  id          :integer          not null, primary key
#  amount      :decimal(10, 2)
#  vat         :integer
#  netto       :decimal(10, 2)
#  project_id  :integer
#  description :string(255)
#  note        :string(255)
#  document_id :integer
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#

