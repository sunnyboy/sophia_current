require 'spec_helper'

describe CopyTask do

  it { should belong_to(:from_library)}
  it { should belong_to(:to_library)}

  it { should have_many(:copy_document_tasks)}


end

# == Schema Information
#
# Table name: copy_tasks
#
#  id              :integer          not null, primary key
#  move            :boolean
#  user_id         :integer
#  from_library_id :integer
#  to_library_id   :integer
#  started_at      :datetime
#  finished_at     :datetime
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#
