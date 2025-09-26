# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :grid_state do
    employment_id 1
    fullpath "MyText"
    fullpath_hash "MyString"
    sql "MyText"
    sql_hash "MyString"
    ids "MyText"
    ids_hash "MyString"
  end
end

# == Schema Information
#
# Table name: grid_states
#
#  id                      :integer          not null, primary key
#  employment_id           :integer
#  fullpath                :text
#  fullpath_hash           :string(255)
#  sql                     :text(2147483647)
#  sql_hash                :string(255)
#  ids                     :text(2147483647)
#  ids_hash                :string(255)
#  last_accessed_at        :datetime
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#  last_viewed_document_id :integer
#
