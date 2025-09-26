require 'spec_helper'

describe DocumentLink do
  it { should belong_to(:source_document)}
  it { should belong_to(:target_document)}
end

# == Schema Information
#
# Table name: document_links
#
#  id                 :integer          not null, primary key
#  target_document_id :integer
#  source_document_id :integer
#  comment            :text
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  reverse_comment    :text
#
