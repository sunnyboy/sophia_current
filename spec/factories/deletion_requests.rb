# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :deletion_request do
    document_id 1
    user_id 1
  end
end

# == Schema Information
#
# Table name: deletion_requests
#
#  id             :integer          not null, primary key
#  document_id    :integer
#  user_id        :integer
#  created_at     :datetime
#  caused_by_move :boolean
#
