# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :copy_document_task do
    copy_task_id 1
    started_at "2015-02-16 11:56:55"
    finished_at "2015-02-16 11:56:55"
  end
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
