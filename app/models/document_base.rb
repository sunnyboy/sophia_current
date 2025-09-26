# encoding: utf-8
class DocumentBase < ActiveRecord::Base
  self.table_name = 'documents'

  acts_as_ordered_taggable

  has_many :shares, foreign_key:  'document_id', inverse_of:  :document, dependent:  :destroy
  has_many :shared_to_users, through:  :shares, source:  :user

  has_many :deletion_requests,
           inverse_of:   :document,
           dependent:    :destroy,
           foreign_key:  'document_id'

  belongs_to :author,  class_name:  'User', inverse_of:  :documents
  belongs_to :library, inverse_of:  :documents

  has_and_belongs_to_many :senders,
    join_table:   'documents_senders',
    class_name:   'Contact',
    foreign_key:  'document_id'

  has_and_belongs_to_many :recipients,
    join_table:   'documents_recipients',
    class_name:   'Contact',
    foreign_key:  'document_id'

  has_many :document_source_links,
           foreign_key: 'source_document_id',
           class_name:  'DocumentLink',
           dependent:   :destroy

  has_many :document_target_links,
           foreign_key: 'target_document_id',
           class_name:  'DocumentLink',
           dependent:   :destroy

  has_many :linked_target_documents,
           through:  :document_source_links,
           source:   :target_document

  has_many :linked_source_documents,
           through:  :document_target_links,
           source:   :source_document

  has_many :documents_projects, foreign_key: 'document_id', dependent: :destroy

  has_many :documents_projects_with_projects_loaded,
           include: :project,
           class_name:  'DocumentsProject',
           foreign_key: 'document_id'

  has_many :documents_projects_added_by_document_amount,
           class_name:  'DocumentsProject',
           foreign_key: 'document_id',
           conditions:  'documents_projects.document_amount_id is not null'

  has_many :documents_projects_added_by_user,
           class_name:  'DocumentsProject',
           foreign_key: 'document_id',
           conditions:  'documents_projects.document_amount_id is  null'

  has_and_belongs_to_many :projects,
    join_table: 'documents_projects',
    foreign_key: 'document_id'

  has_and_belongs_to_many :projects_added_by_document_amount,
                          class_name:  'Project',
                          join_table:  'documents_projects',
                          foreign_key: 'document_id',
                          conditions:  'documents_projects.document_amount_id is not null'

  has_and_belongs_to_many :projects_added_by_user,
                          class_name:  'Project',
                          join_table:  'documents_projects',
                          foreign_key: 'document_id',
                          conditions:  'documents_projects.document_amount_id is null'

  belongs_to :category

  has_many :payments,         inverse_of: :document, foreign_key: 'document_id', order: 'created_at asc', dependent: :destroy
  has_many :document_amounts, inverse_of: :document, foreign_key: 'document_id', order: 'created_at asc', dependent: :destroy

  validates_presence_of :author_id, :content_type, :size, :name, :public_name, :library_id

  before_validation :set_public_name

  before_create :generate_secret_access_code
  after_create :set_implicit_share_to_author

  INITIAL_DOC_ORDER = 'documents.imported_at desc, documents.updated_at desc'
  scope :initial_doc_order, order(INITIAL_DOC_ORDER)

  scope :indexed,             where('last_indexed_at is not null')
  scope :not_indexed,         where('last_indexed_at is     null')
  scope :processing_finished, where('processing_finished_at is not null')

  DOCUMENT_FILE  = 'DocumentFile'
  DOCUMENT       = 'Document'
  DIRECTORY      = 'DocumentDirectory'

  def file?
    self.type == DOCUMENT_FILE
  end

  def document?
    self.type == DOCUMENT
  end

  def directory?
    self.type == DIRECTORY
  end

  def private
    !public?
  end

  alias_method :private?, :private

  def secret_access_code_ok?(code)
    self.secret_access_code == code
  end

  def document_already_linked?(doc_id)
    doc_id = doc_id.to_i
    document_target_links.pluck(:source_document_id).index(doc_id) ||
      document_source_links.pluck(:target_document_id).index(doc_id)
  end

  def document_ok_to_link?(doc_id)
    doc_id = doc_id.to_i
    return false if self.id == doc_id

    self.library.documents.where(['documents.id = ?', doc_id]).first
  end

  def all_linked_documents
    linked_target_documents + linked_source_documents
  end

  # < deletion requests >

  def explicit_deletion_requests_present?
    deletion_requests.explicit_deletion_requests.count > 0
  end

  def move_deletion_requests_present?
    deletion_requests.move_deletion_requests.count > 0
  end

  def set_explicit_deletion_request_present
    self.explicit_deletion_request_present = explicit_deletion_requests_present?
  end

  def set_move_deletion_request_present
    self.move_deletion_request_present = move_deletion_requests_present?
  end

  def set_explicit_deletion_request_present!
    set_explicit_deletion_request_present
    save
  end

  def set_move_deletion_request_present!
    set_move_deletion_request_present
    save
  end

  def set_move_and_explicit_deletion_request_present
    set_move_deletion_request_present
    set_explicit_deletion_request_present
  end

  # </ deletion requests >

  protected

  def set_public_name
    if new_record?
      self.public_name ||= self.name.sub(/\.\w{3,5}$/, '')
    end
  end

  def set_implicit_share_to_author
    Share.share(author, author, self, implicit: true) if author
  end

  def generate_secret_access_code
    self.secret_access_code = SecretySecret.generate_code(25)
  end
end

# == Schema Information
#
# Table name: documents
#
#  id                                :integer          not null, primary key
#  name                              :string(255)
#  size                              :integer
#  content_type                      :string(255)
#  author_id                         :integer
#  library_id                        :integer
#  created_at                        :datetime         not null
#  updated_at                        :datetime         not null
#  category_id                       :integer
#  document_date                     :date
#  version                           :integer
#  type                              :string(255)
#  public                            :boolean          default(TRUE)
#  currency                          :string(255)
#  public_name                       :string(255)
#  uploaded_to_remote_storage_at     :datetime
#  thumbnail_status                  :string(255)
#  time_hours                        :integer
#  time_minutes                      :integer
#  delivery_date                     :date
#  reference                         :string(255)
#  booking_reference                 :string(255)
#  local_thumbnails                  :boolean
#  local_secure_path_prefix          :string(255)
#  imported_at                       :datetime
#  booked                            :boolean
#  dropbox_link                      :string(255)
#  total_payment_date_amount         :decimal(10, 2)
#  total_amount_brutto               :decimal(10, 2)
#  total_amount_netto                :decimal(10, 2)
#  secret_access_code                :string(255)
#  paid                              :integer
#  filled                            :integer
#  last_indexed_at                   :datetime
#  processing_finished_at            :datetime
#  body_of_document_indexed          :boolean
#  bookable                          :boolean
#  explicit_deletion_request_present :boolean
#  move_deletion_request_present     :boolean
#
