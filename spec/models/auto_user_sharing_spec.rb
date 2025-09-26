require 'spec_helper'

describe AutoUserSharing do
  it { should belong_to(:employment)}
  it { should belong_to(:share_to_employment)}
end# == Schema Information
#
# Table name: auto_user_sharings
#
#  id                     :integer(4)      not null, primary key
#  employment_id          :integer(4)
#  share_to_employment_id :integer(4)
#

# == Schema Information
#
# Table name: auto_user_sharings
#
#  id                     :integer          not null, primary key
#  employment_id          :integer
#  share_to_employment_id :integer
#
