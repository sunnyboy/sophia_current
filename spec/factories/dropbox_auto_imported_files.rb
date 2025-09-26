# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :dropbox_auto_imported_file do
    dropbox_auto_import_id 1
    document_id 1
    name "MyString"
    path "MyString"
    library_id 1
  end
end

# == Schema Information
#
# Table name: dropbox_auto_imported_files
#
#  id                     :integer          not null, primary key
#  dropbox_auto_import_id :integer
#  document_id            :integer
#  name                   :string(255)
#  path                   :string(255)
#  library_id             :integer
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#

