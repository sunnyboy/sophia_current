# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :auto_shared_group, class: Group do
    name 'some group'
    after(:create) do |gr|
      gr.users = [FactoryGirl.create(:group_user_1), FactoryGirl.create(:group_user_2)]
    end
  end
end

# == Schema Information
#
# Table name: groups
#
#  id         :integer          not null, primary key
#  name       :string(255)
#  library_id :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#

