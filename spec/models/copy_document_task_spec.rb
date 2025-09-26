require 'spec_helper'

describe CopyDocumentTask do

  it { should belong_to(:document)}
  it { should belong_to(:copy_task)}

end

# == Schema Information
#
# Table name: copy_document_tasks
#
#  id            :integer          not null, primary key
#  copy_task_id  :integer
#  document_id   :integer
#  started_at    :datetime
#  finished_at   :datetime
#  target_doc_id :integer
#
