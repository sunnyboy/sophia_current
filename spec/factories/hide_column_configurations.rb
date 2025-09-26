# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :hide_column_configuration do
    column_configurable_type "MyString"
    column_configurable_id 1
    hide_sender false
    hide_recipient false
    hide_public_name false
    hide_document_date false
    hide_project false
    hide_category false
    hide_imported_at false
    hide_secret_access_code false
    hide_uploader false
  end
end

# == Schema Information
#
# Table name: hide_column_configurations
#
#  id                                     :integer          not null, primary key
#  column_configurable_type               :string(255)
#  column_configurable_id                 :integer
#  library_id                             :integer
#  hide_sender                            :boolean
#  hide_recipient                         :boolean
#  hide_public_name                       :boolean
#  hide_document_date                     :boolean
#  hide_project                           :boolean
#  hide_category                          :boolean
#  hide_imported_at                       :boolean
#  hide_secret_access_code                :boolean
#  hide_uploader                          :boolean
#  hide_filled                            :boolean
#  hide_paid                              :boolean
#  hide_booked                            :boolean
#  hide_tag                               :boolean
#  hide_reference                         :boolean
#  hide_size                              :boolean
#  hide_total_amount_brutto               :boolean
#  hide_total_amount_netto                :boolean
#  hide_total_payment_date_amount         :boolean
#  hide_bookable                          :boolean
#  hide_explicit_deletion_request_present :boolean
#  hide_move_deletion_request_present     :boolean
#
