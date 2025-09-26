# encoding: utf-8
class DeletionRequest < ActiveRecord::Base
  belongs_to :user,     inverse_of:  :deletion_requests
  belongs_to :document, inverse_of:  :deletion_requests,
                        class_name:  'DocumentBase',
                        foreign_key: 'document_id'

  scope :explicit_deletion_requests, where('caused_by_move is false or caused_by_move is null')

  scope :move_deletion_requests, where('caused_by_move is true')

  def inspect_for_event
    "#{user.name}'s request to delete (#{document.id}) #{document.name}"
  end

  def destroy_and_recalculate_document
    self.destroy
    doc = self.document
    if caused_by_move
      doc.set_move_deletion_request_present!
    else
      doc.set_explicit_deletion_request_present!
    end
    doc.share_with_default_users
  end

  class << self
    def bulk_delete_deletion_requests(ids)
      DeletionRequest.transaction do
        DeletionRequest.where(document_id: ids).destroy_all
        DocumentBase.where(id: ids).update_all('explicit_deletion_request_present = 0')
        DocumentBase.where(id: ids).update_all('move_deletion_request_present = 0')
      end
    end

    def create_move(doc, user)
      DeletionRequest.create(
        user:           user,
        document:       doc,
        caused_by_move: true
      )
      doc.set_move_deletion_request_present!
    end

    def  create_explicit(doc, user)
      DeletionRequest.create(
        user:           user,
        document:       doc
      )
      doc.set_explicit_deletion_request_present!
    end
  end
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
