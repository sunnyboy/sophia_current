# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :dropbox_account do
    user_id 1
    access_token "MyString"
    dropbox_user_id "MyString"
    access_token_invalid false
  end
end

# == Schema Information
#
# Table name: dropbox_accounts
#
#  id                   :integer          not null, primary key
#  user_id              :integer
#  access_token         :string(255)
#  dropbox_user_id      :string(255)
#  access_token_invalid :boolean
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#

