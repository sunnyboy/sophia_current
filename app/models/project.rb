# encoding: utf-8
class Project < ActiveRecord::Base
  acts_as_paranoid

  attr_accessible :library_id, :name, :code, :description, :note, :contact_id, :legacy_id
  belongs_to :library, inverse_of: :projects

  belongs_to :contact

  has_and_belongs_to_many :documents,
                          class_name: 'DocumentBase',
                          join_table: 'documents_projects',
                          association_foreign_key: 'document_id'


  has_many  :document_amounts,   inverse_of: :project
  has_many  :documents_projects, inverse_of: :project

  validates_presence_of :name
  validates_presence_of :code

  cattr_accessor :relaxed_mode

  validates_uniqueness_of :code,
                          scope: :library_id,
                          case_sensitive: false,
                          unless: -> { Project.relaxed_mode }

  validates_uniqueness_of :name,
                          scope: :library_id,
                          case_sensitive: false,
                          unless: -> { Project.relaxed_mode }

  scope :global, where('library_id is null')

  scope :ordered_by_name, order('name')

  after_destroy do |destroyed_project|
    DocumentsProject.where(project_id: destroyed_project).delete_all
  end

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
    self.document_count = self.documents.count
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
# Table name: projects
#
#  id             :integer          not null, primary key
#  name           :string(255)
#  library_id     :integer
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  code           :string(255)
#  description    :string(255)
#  note           :text
#  contact_id     :integer
#  deleted_at     :datetime
#  legacy_id      :string(255)
#  document_count :integer          default(0)
#
