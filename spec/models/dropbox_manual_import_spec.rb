require 'spec_helper'

describe DropboxManualImport do

  it { should belong_to(:user)}
  it { should belong_to(:library)}

end

# == Schema Information
#
# Table name: dropbox_manual_imports
#
#  id         :integer          not null, primary key
#  user_id    :integer
#  state      :text
#  struct     :text(2147483647)
#  library_id :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
