# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :saved_query_share do
    message "MyText"
    implicit false
    saved_query_id 1
    share_owner_id 1
    user_id 1
  end
end

# == Schema Information
#
# Table name: saved_query_shares
#
#  id                            :integer          not null, primary key
#  message                       :text
#  implicit                      :boolean
#  saved_query_id                :integer
#  share_owner_id                :integer
#  user_id                       :integer
#  created_at                    :datetime         not null
#  updated_at                    :datetime         not null
#  last_accessed_at              :datetime
#  quick_access                  :boolean
#  dynamic                       :boolean
#  ad_hoc                        :boolean
#  ad_hoc_code                   :string(255)
#  sharing_unsharing_in_progress :datetime
#  count                         :integer
#
