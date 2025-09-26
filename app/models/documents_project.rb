# encoding: utf-8
class DocumentsProject < ActiveRecord::Base
  belongs_to :document_amount

  belongs_to :project, inverse_of: :documents_projects
  belongs_to :document, class_name: 'Document'

  scope :added_by_document_amount, where('document_amount_id is not null')
  scope :added_by_user, where('document_amount_id is null')

  def added_by_document_amount?
    document_amount_id
  end

  def added_by_user?
    !document_amount_id
  end
end

# == Schema Information
#
# Table name: documents_projects
#
#  id                 :integer          not null, primary key
#  document_id        :integer
#  project_id         :integer
#  document_amount_id :integer
#
