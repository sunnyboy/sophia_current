# encoding: utf-8
class Library < ActiveRecord::Base

  scope :with_global_attribute_scope, where('global_attribute_scope is not null')

  has_many :employments, inverse_of: :library, dependent: :destroy

  has_many :administrative_employments,
           class_name: 'Employment',
           conditions: ['employments.role = ? ', Employment::ROLES[:admin]],
           dependent: :destroy

  has_many :users, through: :employments
  has_many :admins, through: :administrative_employments, source: :user

  has_many :groups, inverse_of: :library, order: 'groups.name', dependent: :destroy


  # <ATTRIBUTES>
  has_many :projects,   inverse_of: :library, order: 'projects.code',   dependent: :destroy
  has_many :contacts,   inverse_of: :library, order: 'contacts.name',   dependent: :destroy
  has_many :categories, inverse_of: :library, order: 'categories.code', dependent: :destroy
  # </ATTRIBUTES>


  has_many :hide_column_configurations, inverse_of: :library, dependent: :destroy
  has_many :dropbox_manual_imports, inverse_of: :library, dependent: :destroy
  has_many :dropbox_auto_imported_files, inverse_of: :library, dependent: :destroy

  # has_many :documents, inverse_of: :library

  has_many :documents,
           inverse_of: :library,
           class_name: 'DocumentBase',
           foreign_key: 'library_id',
           dependent: :destroy

  has_many :invitations, inverse_of: :library, dependent: :destroy

  has_many :payment_types, inverse_of: :library, dependent: :destroy

  has_many :saved_queries, inverse_of: :library, dependent: :destroy

  has_many :addresses,   as: :locatable,  dependent: :destroy
  has_many :telephones,  as: :callable,   dependent: :destroy
  has_many :emails,      as: :emailable,  dependent: :destroy

  # Yes, I duplicate the associations as a workaround for weird loading of classes in the test environment
  # has_many :taggings,
  #   class_name: 'ActsAsTaggableOn::Tagging',
  #   foreign_key: 'tagger_id'
  # has_many :tags,
  #   class_name: 'ActsAsTaggableOn::Tag',
  #   through: :taggings

  validates_presence_of :name
  validates_presence_of :code

  validates_uniqueness_of :name, case_sensitive:  false
  validates_uniqueness_of :code, case_sensitive:  false

  accepts_nested_attributes_for :addresses, allow_destroy: true
  accepts_nested_attributes_for :telephones, allow_destroy: true
  accepts_nested_attributes_for :emails, allow_destroy: true

  acts_as_tagger

  before_destroy :remove_library_search_index

  attr_accessor :no_index

  def projects_with_global
    attributes_with_global(:projects, Project)
  end

  def contacts_with_global
    attributes_with_global(:contacts, Contact)
  end

  def categories_with_global
    attributes_with_global(:categories, Category)
  end

  def attributes_with_global(assoc, model_klass)
    if global_attribute_scope
      model_klass.where('library_id is null or library_id = ?', self.id)
    else
      send(assoc)
    end
  end


  def setup_library_search_index
    LibraryIndexingSetupWorker.perform_async(self.id)
  end

  def remove_library_search_index
    LibraryIndexRemovalWorker.perform_async(self.id)
  end

  def name_and_code
    "#{name} (#{code})"
  end

  def inspect_for_event
    name_and_code
  end

  def find_matching_users(str)
    if str.blank?
      self.users
    else
      self.users.non_ad_hoc.where(["users.name #{Wice::Defaults::STRING_MATCHING_OPERATOR} ?", '%' + str + '%'])
    end
  end

  def find_matching_employments(str)
    if str.blank?
      self.employments.no_ad_hoc
    else
      self.employments.no_ad_hoc.where(["users.name #{Wice::Defaults::STRING_MATCHING_OPERATOR} ?", '%' + str + '%'])
    end
  end

  def find_matching_groups(str)
    if str.blank?
      self.groups
    else
      self.groups.where(["groups.name #{Wice::Defaults::STRING_MATCHING_OPERATOR} ?", '%' + str + '%'])
    end
  end

  def destroy_all_employments!
    Employment.where(library_id: self).destroy_all
  end

  def destroy_all_saved_queries!
    saved_queries.each { |sq| sq.destroy_and_revoke_all_shares!(false) }
  end

  def destroy_all_paranoid_data!
    [Category, Invitation, Project, ZipRequest].each do |klass|
      klass.where(library_id: self).destroy_all # to run all AR callback for existing records
      klass.where(library_id: self).delete_all! # to delete deleted (paranoid) records for real
    end
  end
end

# == Schema Information
#
# Table name: libraries
#
#  id                     :integer          not null, primary key
#  code                   :string(255)
#  name                   :string(255)
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  vat                    :string(255)
#  id_number              :string(255)
#  indexing_setup         :datetime
#  global_attribute_scope :boolean
#
