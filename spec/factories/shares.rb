# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :share do
    document_id 1
    user_id 1
    message "MyText"
  end


end

# == Schema Information
#
# Table name: shares
#
#  id                           :integer          not null, primary key
#  document_id                  :integer
#  user_id                      :integer
#  share_owner_id               :integer
#  message                      :text
#  implicit                     :boolean          default(FALSE)
#  created_at                   :datetime         not null
#  updated_at                   :datetime         not null
#  auto_group_sharing_id        :integer
#  auto_user_sharing            :boolean          default(FALSE)
#  ad_hoc                       :boolean          default(FALSE)
#  ad_hoc_code                  :string(255)
#  dynamic_saved_query_share_id :integer
#

