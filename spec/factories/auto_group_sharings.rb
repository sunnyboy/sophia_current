# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :auto_group_sharing, class: AutoGroupSharing do
    association :group, factory: :auto_shared_group
  end
end

# == Schema Information
#
# Table name: auto_group_sharings
#
#  id            :integer          not null, primary key
#  employment_id :integer
#  group_id      :integer
#

