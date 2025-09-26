# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :event do
    created_at "2012-11-13 13:53:58"
    done_by_user_id 1
    action 1
    document_id 1
    user_as_object_id 1
  end
end

# == Schema Information
#
# Table name: events
#
#  id                    :integer          not null, primary key
#  created_at            :datetime
#  action                :string(255)
#  library_id            :integer
#  library_name          :string(255)
#  subject_type          :string(255)
#  subject_id            :integer
#  subject_type_copy     :string(255)
#  subject_description   :string(255)
#  _object_type          :string(255)
#  _object_id            :integer
#  _object_type_copy     :string(255)
#  _object_description   :string(255)
#  recipient_type        :string(255)
#  recipient_id          :integer
#  recipient_type_copy   :string(255)
#  recipient_description :string(255)
#  cause_type            :string(255)
#  cause_id              :integer
#  cause_type_copy       :string(255)
#  cause_description     :string(255)
#

