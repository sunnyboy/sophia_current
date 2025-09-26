# encoding: utf-8
class CopyDocumentTask < ActiveRecord::Base
  belongs_to :copy_task, inverse_of: :copy_document_tasks

  belongs_to :document,
             class_name: 'DocumentBase',
             foreign_key: 'document_id'

  scope :finished,     where('copy_document_tasks.finished_at is not null')
  scope :not_finished, where('copy_document_tasks.finished_at is     null')

  def finished?
    finished_at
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
