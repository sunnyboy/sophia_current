# encoding: utf-8
class DocumentLink < ActiveRecord::Base
  belongs_to :source_document,
             inverse_of:  :document_source_links,
             class_name:  'DocumentBase',
             foreign_key: 'source_document_id'

  belongs_to :target_document,
             inverse_of:  :document_target_links,
             class_name:  'DocumentBase',
             foreign_key: 'target_document_id'

  validates_presence_of :source_document_id, :target_document_id

  def self.link(source, target, comment)
    DocumentLink.new.tap do |link|
      link.source_document = source
      link.target_document = target
      link.comment         = comment
      link.save
    end
  end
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
