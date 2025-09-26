# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :file_content do
    document_id 1
    content "MyText"
  end
end

# == Schema Information
#
# Table name: file_contents
#
#  id               :integer          not null, primary key
#  content          :binary(16777215)
#  contentable_id   :integer
#  contentable_type :string(255)
#

