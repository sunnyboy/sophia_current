require 'spec_helper'

describe DropboxAccount do
  it { should belong_to(:user)}
  it { should have_many(:dropbox_auto_imports)}

  let(:user){FactoryGirl.build(:user, :email => 'foo@email.com')}

  subject{DropboxAccount.for_user(user)}

  its(:configured?){should be_false}



end

# == Schema Information
#
# Table name: dropbox_accounts
#
#  id                   :integer          not null, primary key
#  user_id              :integer
#  access_token         :string(255)
#  dropbox_user_id      :string(255)
#  access_token_invalid :boolean
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#

