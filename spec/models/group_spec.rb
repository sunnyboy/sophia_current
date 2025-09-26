require 'spec_helper'

describe Group do
  it { should belong_to(:library)}

  it { should have_and_belong_to_many(:users)}

  it { should have_many(:auto_group_sharings)}

end

# == Schema Information
#
# Table name: groups
#
#  id         :integer          not null, primary key
#  name       :string(255)
#  library_id :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#

