# encoding: utf-8
class SqShareBasedDocumentException < ActiveRecord::Base
 belongs_to :saved_query_share, inverse_of: :sq_share_based_document_exceptions

 belongs_to :document,
            class_name: 'DocumentBase',
            foreign_key: 'document_id'
end

# == Schema Information
#
# Table name: sq_share_based_document_exceptions
#
#  id                   :integer          not null, primary key
#  saved_query_share_id :integer
#  document_id          :integer
#
