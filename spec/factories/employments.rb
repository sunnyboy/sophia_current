# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :employment do
    status 1
    role 2
  end

end

# == Schema Information
#
# Table name: employments
#
#  id              :integer          not null, primary key
#  user_id         :integer
#  library_id      :integer
#  status          :integer
#  role            :integer
#  qa_visible      :boolean
#  filters_visible :boolean
#
