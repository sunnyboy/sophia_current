# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :user do
    name 'Alexandre The Great'
    email 'alexandre@macedonia.mk'
    password 'qazqaz'
    password_confirmation 'qazqaz'
    confirmed_at(Date.current - 1)
  end

  factory :another_user, class: User do
    name 'Another user'
    email 'another@macedonia.mk'
    password 'qazqaz'
    password_confirmation 'qazqaz'
    confirmed_at(Date.current - 1)
  end

  factory :ibm_user, class: User do
    name 'IBM user user'
    email 'alexandre1@macedonia.mk'
    password 'qazqaz'
    password_confirmation 'qazqaz'
    confirmed_at(Date.current - 1)
  end


  factory :apple_user, class: User do
    name 'Apple user apple'
    email 'alexandre_apple@macedonia.mk'
    password 'qazqaz'
    password_confirmation 'qazqaz'
    confirmed_at(Date.current - 1)
  end

  5.times do |_time|
    time = _time + 1
    factory "auto_shared_user_#{time}".intern, class: User do
      name "auto shared user #{time}"
      email "user#{time}@macedonia.mk"
      password 'qazqaz'
      password_confirmation 'qazqaz'
      confirmed_at(Date.current - time)
    end
  end

  5.times do |_time|
    time = _time + 1
    factory "group_user_#{time}".intern, class: User do
      name "group user #{time}"
      email "group_user#{time}@macedonia.mk"
      password 'qazqaz'
      password_confirmation 'qazqaz'
      confirmed_at(Date.current - time)
    end
  end

  factory :new_user_for_group, class: User do
    name "new group user"
    email "new_group_user@macedonia.mk"
    password 'qazqaz'
    password_confirmation 'qazqaz'
    confirmed_at(Date.current - 3)
  end


  factory :yuricson, class: User do
    name 'yuricson'
    email 'yuricson@macedonia.mk'
    password 'qazqaz'
    password_confirmation 'qazqaz'
    confirmed_at(Date.current - 1)
  end



  factory :shmuricson, class: User do
    name 'shmuricson'
    email 'shmuricson@macedonia.mk'
    password 'qazqaz'
    password_confirmation 'qazqaz'
    confirmed_at(Date.current - 1)
  end

end

# == Schema Information
#
# Table name: users
#
#  id                        :integer          not null, primary key
#  language                  :string(255)
#  name                      :string(255)
#  super_admin               :boolean
#  position_id               :integer
#  email                     :string(255)      default(""), not null
#  encrypted_password        :string(255)      default(""), not null
#  reset_password_token      :string(255)
#  reset_password_sent_at    :datetime
#  remember_created_at       :datetime
#  sign_in_count             :integer          default(0)
#  current_sign_in_at        :datetime
#  last_sign_in_at           :datetime
#  current_sign_in_ip        :string(255)
#  last_sign_in_ip           :string(255)
#  confirmation_token        :string(255)
#  confirmed_at              :datetime
#  confirmation_sent_at      :datetime
#  unconfirmed_email         :string(255)
#  created_at                :datetime         not null
#  updated_at                :datetime         not null
#  last_page_before_sign_out :text
#  setup_done                :boolean
#  ad_hoc                    :boolean          default(FALSE)
#  last_library_id           :integer
#  time_zone                 :string(255)
#

