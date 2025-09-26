# encoding: utf-8
class Contact < ActiveRecord::Base
  include ThumbnailMixin

  scope :ordered_by_name, order('name')

  cattr_accessor :relaxed_mode

  attr_accessible :library_id, :first_name, :legacy_id,
                  :last_name, :middle_name, :note, :title,
                  :thumbnail_key, :company_name

  belongs_to :library, inverse_of: :contacts

  has_and_belongs_to_many :docs_with_senders,
    join_table:               'documents_senders',
    class_name:               'DocumentBase',
    association_foreign_key:  'document_id'

  has_and_belongs_to_many :docs_with_recipients,
    join_table:               'documents_recipients',
    class_name:               'DocumentBase',
    association_foreign_key:  'document_id'


  has_and_belongs_to_many :to_contacts_saved_queries,
                          class_name:  'SavedQuery',
                          join_table:  'saved_queries_to_contacts',
                          foreign_key: 'contact_id'

  has_and_belongs_to_many :from_contacts_saved_queries,
                          class_name:  'SavedQuery',
                          join_table:  'saved_queries_from_contacts',
                          foreign_key: 'contact_id'


  validate :either_person_name_or_company_name_should_be_present

  validates_uniqueness_of :last_name,
                          scope: [:library_id, :first_name, :company_name],
                          case_sensitive: false,
                          allow_blank: true,
                          unless: -> { Project.relaxed_mode }


  validates_uniqueness_of :company_name,
                          scope: [:library_id, :last_name],
                          case_sensitive: false,
                          allow_blank: true,
                          unless: -> { Project.relaxed_mode }


  before_save :update_name

  after_destroy :delete_thumbnails

  scope :global, where('library_id is null')

  def update_name
    name_present = ! [first_name, middle_name, last_name].all?(&:blank?)
    company_present = !company_name.blank?

    fullname = if name_present
      ([last_name, middle_name, first_name].join(' ') + (title.blank? ? '' : ", #{title}")).gsub(/  /, ' ')
    end

    self.name = if name_present && company_present
      "#{fullname} (#{company_name})"
    elsif name_present
      fullname
    else
      company_name
    end
  end

  def inspect_for_event
    name
  end

  def self.find_contacts_which_appear_as_recipients_on_docs_where_one_of_a_certain_list_of_sender_contacts_is_present(sender_ids, search_term, ids_to_exclude = nil)

    sql = %! select distinct `contacts`.*
        from `contacts`
        inner join `documents_recipients` on (`documents_recipients`.`contact_id` = `contacts`.`id`)
        inner join `documents` on (`documents_recipients`.`document_id` = `documents`.`id`)
        inner join `documents_senders` on (`documents_senders`.`document_id` = `documents`.`id`)
      where
        `documents_senders`.`contact_id` in ( ? )
        and `contacts`.`name` like ? !

    opts = [sql, sender_ids, '%' + search_term + '%']

    if ids_to_exclude
      opts[0] << " and `contacts`.`id` not in (?) "
      opts << ids_to_exclude
    end

    Contact.find_by_sql opts
  end

  def recalculate_document_count
    self.document_senders_count    = self.docs_with_senders.count
    self.document_recipients_count = self.docs_with_recipients.count
    save
  end

  def global?
    library.nil?
  end

  def name_with_global
    if global?
      self.name + ' / ' + 'global'._
    else
      self.name
    end
  end

  protected

  def some_person_name_present?
    !last_name.blank? || !middle_name.blank? || !first_name.blank?
  end

  def either_person_name_or_company_name_should_be_present
    if !some_person_name_present? && company_name.blank?
       errors.add(:last_name, 'contact.error.either_person_name_or_company_name_should_be_present'._)
    end
  end
end

# == Schema Information
#
# Table name: contacts
#
#  id                        :integer          not null, primary key
#  first_name                :string(255)
#  last_name                 :string(255)
#  middle_name               :string(255)
#  library_id                :integer
#  created_at                :datetime         not null
#  updated_at                :datetime         not null
#  name                      :string(255)
#  title                     :string(255)
#  note                      :text
#  thumbnail_key             :string(255)
#  deleted_at                :datetime
#  company_name              :string(255)
#  legacy_id                 :string(255)
#  document_senders_count    :integer          default(0)
#  document_recipients_count :integer          default(0)
#
