# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :dropbox_auto_import do
    dropbox_account_id 1
  end
end

# == Schema Information
#
# Table name: dropbox_auto_imports
#
#  id                 :integer          not null, primary key
#  dropbox_account_id :integer
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#

