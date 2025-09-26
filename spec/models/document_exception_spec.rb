require 'spec_helper'

describe DocumentException do

  it { should belong_to(:saved_query)}
  it { should belong_to(:document)}

end

# == Schema Information
#
# Table name: document_exceptions
#
#  id             :integer          not null, primary key
#  saved_query_id :integer
#  document_id    :integer
#

