# encoding: utf-8
class DropboxAutoImportedFile < ActiveRecord::Base
  attr_accessible :document, :dropbox_auto_import, :library, :name, :path

  belongs_to :document, class_name: 'DocumentBase'

  belongs_to :dropbox_auto_import, inverse_of: :dropbox_auto_imported_files
  belongs_to :library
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
