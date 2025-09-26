
require 'spec_helper'

describe DropboxAutoImport do


  it { should belong_to(:dropbox_account)}
  it { should have_many(:dropbox_auto_imported_files)}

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

