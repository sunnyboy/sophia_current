# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :library do
    name 'Pogio'
    code 'PG'
  end
  factory :library_ibm, class: Library do
    name 'IBM'
    code 'IBM'
  end
  factory :library_apple, class: Library do
    name 'Apple'
    code 'Apple'
  end
  factory :library_hp, class: Library do
    name 'HP'
    code 'HP'
  end
  factory :library_omnicorp, class: Library do
    name 'Omnicorp'
    code 'OMC2'
  end

end

# == Schema Information
#
# Table name: libraries
#
#  id                     :integer          not null, primary key
#  code                   :string(255)
#  name                   :string(255)
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  vat                    :string(255)
#  id_number              :string(255)
#  indexing_setup         :datetime
#  global_attribute_scope :boolean
#
