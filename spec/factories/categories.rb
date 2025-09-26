# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do

  factory :category_a, class: Category do
    name "doc type a"
    code 'CC'
  end

  factory :category_b, class: Category do
    name "doc type b"
  end

  factory :category_c, class: Category do
    name "doc type c"
  end



end

# == Schema Information
#
# Table name: categories
#
#  id             :integer          not null, primary key
#  name           :string(255)
#  library_id     :integer
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  code           :string(255)
#  description    :string(255)
#  note           :text
#  deleted_at     :datetime
#  document_count :integer          default(0)
#
