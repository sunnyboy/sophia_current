require 'spec_helper'

describe Telephone do
  it { should belong_to(:callable)}

end

# == Schema Information
#
# Table name: telephones
#
#  id            :integer          not null, primary key
#  tag           :string(255)
#  number        :string(255)
#  callable_id   :integer
#  callable_type :string(255)
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#

