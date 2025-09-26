# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :zip_request_download_file do
    doc_id 1
    zip_request_id 1
    finished_at "2013-12-07 18:17:25"
  end
end

# == Schema Information
#
# Table name: zip_request_download_files
#
#  id                           :integer          not null, primary key
#  zip_request_id               :integer
#  document_id                  :integer
#  finished_at                  :datetime
#  full_path_to_downloaded_file :string(255)
#  version                      :integer
#
