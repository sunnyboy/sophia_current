require 'spec_helper'

describe Address do
  it { should belong_to(:locatable)}
end

# == Schema Information
#
# Table name: addresses
#
#  id             :integer          not null, primary key
#  tag            :string(255)
#  street         :string(255)
#  number         :string(255)
#  postcode       :string(255)
#  place          :string(255)
#  country        :string(255)
#  locatable_id   :integer
#  locatable_type :string(255)
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#

