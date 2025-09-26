require 'spec_helper'

describe Email do
  it { should belong_to(:emailable)}

  it 'validates correct email' do
    email = Email.new(
      emailable_id:   1,
      emailable_type: 1,
      email: "foo@bar.com",
    )

    email.save.should be_true


  end

  it 'does not validates incorrect email' do
    email = Email.new(
      emailable_id:   1,
      emailable_type: 1,
      email: "foobar.com",
    )
    email.save.should be_false
    email.errors[:email].should be_true
  end

end

# == Schema Information
#
# Table name: emails
#
#  id             :integer          not null, primary key
#  email          :string(255)
#  emailable_id   :integer
#  emailable_type :string(255)
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#

