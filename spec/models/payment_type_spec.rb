require 'spec_helper'

describe PaymentType do

  it { should belong_to(:library)}
  it { should have_many(:payments)}


end

# == Schema Information
#
# Table name: payment_types
#
#  id         :integer          not null, primary key
#  name       :string(255)
#  library_id :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#

