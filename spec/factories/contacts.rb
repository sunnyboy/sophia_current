# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do

  factory :contact1, class: Contact do
    first_name 'Alexandre'
    last_name 'Macedonian'
    middle_name ''
    company_name ''
    title 'Sir'
  end


  factory :contact2, class: Contact do
    first_name ''
    last_name ''
    middle_name ''
    company_name 'DHL'
    title 's.r.o.'
  end


  factory :contact3, class: Contact do
    first_name 'Katja'
    last_name 'Shmatja'
    middle_name ''
    company_name 'MS'
    title 'Madam'
  end


  factory :contact4, class: Contact do
    first_name 'Maxim'
    last_name 'Jansens'
    middle_name ''
    company_name ''
    title 'Mr'
  end


  factory :contact5, class: Contact do
    first_name 'Dirk'
    last_name 'Jansens'
    middle_name ''
    company_name 'DP3'
    title 'Sir'
  end


  factory :contact6, class: Contact do
    first_name 'Laurent'
    last_name 'Sansonetti'
    middle_name ''
    company_name ''
    title 'Mr'
  end


end

# == Schema Information
#
# Table name: contacts
#
#  id                        :integer          not null, primary key
#  first_name                :string(255)
#  last_name                 :string(255)
#  middle_name               :string(255)
#  library_id                :integer
#  created_at                :datetime         not null
#  updated_at                :datetime         not null
#  name                      :string(255)
#  title                     :string(255)
#  note                      :text
#  thumbnail_key             :string(255)
#  deleted_at                :datetime
#  company_name              :string(255)
#  legacy_id                 :string(255)
#  document_senders_count    :integer          default(0)
#  document_recipients_count :integer          default(0)
#
