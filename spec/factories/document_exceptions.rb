# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :document_exception do
    saved_query_id 1
    document_id 1
  end
end

# == Schema Information
#
# Table name: document_exceptions
#
#  id             :integer          not null, primary key
#  saved_query_id :integer
#  document_id    :integer
#

