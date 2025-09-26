# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :copy_task do
    move false
    employment_id 1
    started_at "2015-02-16 11:54:03"
    finished_at_datetime "MyString"
  end
end

# == Schema Information
#
# Table name: copy_tasks
#
#  id              :integer          not null, primary key
#  move            :boolean
#  user_id         :integer
#  from_library_id :integer
#  to_library_id   :integer
#  started_at      :datetime
#  finished_at     :datetime
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#
