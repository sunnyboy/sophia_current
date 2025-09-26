# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :zip_request do
    library_id 1
    ids "MyText"
    _hash "MyText"
    finished_at "2013-12-07 18:15:11"
    failed false
    email_sent_at "2013-12-07 18:15:11"
    recipient_id 1
  end
end

# == Schema Information
#
# Table name: zip_requests
#
#  id                    :integer          not null, primary key
#  library_id            :integer
#  recipient_id          :integer
#  ids                   :text(2147483647)
#  _hash                 :string(255)
#  finalizing_started_at :datetime
#  finished_at           :datetime
#  email_sent_at         :datetime
#  failed                :boolean
#  created_at            :datetime         not null
#  updated_at            :datetime         not null
#  size                  :integer
#  ids_hash              :string(255)
#  versions_hash         :string(255)
#  last_downloaded_at    :datetime
#  deleted_at            :datetime
#
