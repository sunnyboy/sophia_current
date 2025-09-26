require 'spec_helper'

describe Position do
  it { should have_many(:users)}
end

# == Schema Information
#
# Table name: positions
#
#  id         :integer          not null, primary key
#  code       :string(255)
#  name       :string(255)
#  text       :text
#  note       :text
#  created_at :datetime         not null
#  updated_at :datetime         not null
#

