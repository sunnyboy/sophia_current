# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :auto_user_sharing do
  end
end

# == Schema Information
#
# Table name: auto_user_sharings
#
#  id                     :integer          not null, primary key
#  employment_id          :integer
#  share_to_employment_id :integer
#

