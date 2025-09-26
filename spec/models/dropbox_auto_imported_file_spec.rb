require 'spec_helper'

describe DropboxAutoImportedFile do

  it { should belong_to(:dropbox_auto_import)}

  it { should belong_to(:library)}
  it { should belong_to(:document)}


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

