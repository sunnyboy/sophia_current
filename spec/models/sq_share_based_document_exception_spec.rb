require 'spec_helper'

describe SqShareBasedDocumentException do

  it { should belong_to(:saved_query_share)}
  it { should belong_to(:document)}

end

# == Schema Information
#
# Table name: sq_share_based_document_exceptions
#
#  id                   :integer          not null, primary key
#  saved_query_share_id :integer
#  document_id          :integer
#

