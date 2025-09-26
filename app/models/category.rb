# encoding: utf-8
class Category < ActiveRecord::Base
  acts_as_paranoid

  attr_accessible :library_id, :name, :code, :note, :description
  belongs_to :library, inverse_of: :categories

  cattr_accessor :relaxed_mode
  validates_presence_of :name, unless: -> { Category.relaxed_mode }

  validates_uniqueness_of :code,
                          case_sensitive: false,
                          scope:  :library_id,
                          unless: -> { Category.relaxed_mode }

  validates_uniqueness_of :name,
                          case_sensitive: false,
                          scope:  :library_id,
                          unless: -> { Category.relaxed_mode }

  has_many :documents, class_name: 'DocumentBase', dependent: :nullify

  scope :global, where('library_id is null')

  def inspect_for_event
    name
  end

  def code_and_name
    code.blank? ? name : "#{code} (#{name})"
  end

  def code_or_name
    code.blank? ? name : code
  end

  def recalculate_document_count
    self.document_count    = self.documents.count
    save
  end

  def global?
    library.nil?
  end

  def code_and_name_with_global
    if global?
      self.code_and_name + ' / ' + 'global'._
    else
      self.code_and_name
    end
  end

  def code_or_name_with_global
    if global?
      self.code_and_name + ' / ' + 'global'._
    else
      self.code_and_name
    end
  end


end

# == Schema Information
#
# Table name: categories
#
#  id             :integer          not null, primary key
#  name           :string(255)
#  library_id     :integer
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  code           :string(255)
#  description    :string(255)
#  note           :text
#  deleted_at     :datetime
#  document_count :integer          default(0)
#
