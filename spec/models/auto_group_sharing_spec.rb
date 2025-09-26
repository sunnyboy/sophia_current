require 'spec_helper'

describe AutoGroupSharing do
  it { should belong_to(:group)}
  it { should belong_to(:employment)}
  it { should have_many(:shares)}
end# == Schema Information
#
# Table name: auto_group_sharings
#
#  id            :integer(4)      not null, primary key
#  employment_id :integer(4)
#  group_id      :integer(4)
#

# == Schema Information
#
# Table name: auto_group_sharings
#
#  id            :integer          not null, primary key
#  employment_id :integer
#  group_id      :integer
#
