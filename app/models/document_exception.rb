# encoding: utf-8
class DocumentException < ActiveRecord::Base
 belongs_to :saved_query, inverse_of: :document_exceptions

 belongs_to :document,
            class_name: 'DocumentBase',
            foreign_key: 'document_id'
end

# == Schema Information
#
# Table name: document_exceptions
#
#  id             :integer          not null, primary key
#  saved_query_id :integer
#  document_id    :integer
#
