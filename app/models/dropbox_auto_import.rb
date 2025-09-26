# encoding: utf-8
class DropboxAutoImport < ActiveRecord::Base
  attr_accessible :dropbox_account, :dropbox_account_id

  belongs_to :dropbox_account, inverse_of: :dropbox_auto_imports

  has_many :dropbox_auto_imported_files, inverse_of: :dropbox_auto_import
end

# == Schema Information
#
# Table name: dropbox_auto_imports
#
#  id                 :integer          not null, primary key
#  dropbox_account_id :integer
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#
