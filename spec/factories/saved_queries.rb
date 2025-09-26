# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :saved_query do
    from "MyString"
    to "MyString"
    name "MyString"
    date "2013-03-28"
    owner "MyString"
    project_id 1
    category_id 1
    library_id 1
  end
end

# == Schema Information
#
# Table name: saved_queries
#
#  id                                :integer          not null, primary key
#  name                              :string(255)
#  from                              :string(255)
#  to                                :string(255)
#  public_name                       :string(255)
#  date_from                         :date
#  date_to                           :date
#  owner                             :string(255)
#  library_id                        :integer
#  created_at                        :datetime         not null
#  updated_at                        :datetime         not null
#  or_no_project                     :boolean
#  or_no_category                    :boolean
#  version                           :integer
#  imported_at_from                  :date
#  imported_at_to                    :date
#  or_no_from                        :boolean
#  or_no_to                          :boolean
#  project                           :string(255)
#  category                          :string(255)
#  filled                            :string(255)
#  booked                            :boolean
#  paid                              :string(255)
#  count                             :integer
#  or_no_tag                         :boolean
#  tag                               :string(255)
#  reference                         :string(255)
#  size_from                         :decimal(10, 2)
#  size_to                           :decimal(10, 2)
#  total_amount_brutto_from          :decimal(10, 2)
#  total_amount_brutto_to            :decimal(10, 2)
#  total_amount_netto_from           :decimal(10, 2)
#  total_amount_netto_to             :decimal(10, 2)
#  total_payment_date_amount_from    :decimal(10, 2)
#  total_payment_date_amount_to      :decimal(10, 2)
#  bookable                          :boolean
#  explicit_deletion_request_present :boolean
#  move_deletion_request_present     :boolean
#
