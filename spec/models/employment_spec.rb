require 'spec_helper'

describe Employment do
  it { should belong_to(:user)}
  it { should belong_to(:library)}

  it { should have_many(:auto_user_sharings)}
  it { should have_many(:auto_group_sharings)}


  it { should have_many(:grid_states)}


  describe "ROLES" do
    it 'should include all roles' do
      Employment::ROLES.should include(:super_admin)
      Employment::ROLES.should include(:admin)
      Employment::ROLES.should include(:author)
      Employment::ROLES.should include(:editor)
      Employment::ROLES.should include(:reader)
    end
  end
end

# == Schema Information
#
# Table name: employments
#
#  id              :integer          not null, primary key
#  user_id         :integer
#  library_id      :integer
#  status          :integer
#  role            :integer
#  qa_visible      :boolean
#  filters_visible :boolean
#
