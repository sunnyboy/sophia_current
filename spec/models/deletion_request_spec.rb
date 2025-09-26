require 'spec_helper'

describe DeletionRequest do
    it { should belong_to(:user)}
    it { should belong_to(:document)}
end

# == Schema Information
#
# Table name: deletion_requests
#
#  id             :integer          not null, primary key
#  document_id    :integer
#  user_id        :integer
#  created_at     :datetime
#  caused_by_move :boolean
#
