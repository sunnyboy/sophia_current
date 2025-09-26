require 'spec_helper'

describe Library do
  it { should have_many(:employments)}
  it { should have_many(:invitations)}
  it { should have_many(:users)}
  it { should have_many(:groups)}
  it { should have_many(:contacts)}
  it { should have_many(:projects)}
  it { should have_many(:categories)}

  it { should have_many(:addresses)}
  it { should have_many(:telephones)}
  it { should have_many(:emails)}
  it { should have_many(:payment_types)}

end

# == Schema Information
#
# Table name: libraries
#
#  id                     :integer          not null, primary key
#  code                   :string(255)
#  name                   :string(255)
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  vat                    :string(255)
#  id_number              :string(255)
#  indexing_setup         :datetime
#  global_attribute_scope :boolean
#
