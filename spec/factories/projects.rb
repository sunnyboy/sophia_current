# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :project do
    name "MyString"
    code 'MS'
    library_id 1
  end

  factory :project_a, class: Project  do
    name "project a"
    code 'AA'
  end

  factory :project_b, class: Project do
    name "project b"
    code 'BB'
  end

  factory :project_c, class: Project do
    name "project c"
    code 'CC'
  end

end

# == Schema Information
#
# Table name: projects
#
#  id             :integer          not null, primary key
#  name           :string(255)
#  library_id     :integer
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  code           :string(255)
#  description    :string(255)
#  note           :text
#  contact_id     :integer
#  deleted_at     :datetime
#  legacy_id      :string(255)
#  document_count :integer          default(0)
#
