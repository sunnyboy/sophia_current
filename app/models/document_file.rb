# encoding: utf-8
class DocumentFile < DocumentBase
  include DocumentAndDocumentVersionMixin

  CONCURRENT_DELETES = true

  has_many :document_versions, foreign_key: 'document_id'

  has_one :file_content, as: :contentable, dependent: :destroy

  before_create :set_version
  before_save :upgrade_to_document_if_needed

  before_save :calculate_paid_no_paid
  before_save :check_booked

  after_create :share_with_default_users

  before_destroy :cleanup_on_deletion!
  after_destroy  :cleanup_on_deletion_postmortem!

  attr_accessor :tempfile

  attr_reader :upgrade_to_document_happened

  CURRENCIES = %w(EUR USD CZK RMB SKK GBP RUB SFR).sort
  DEFAULT_CURRENCY = 'EUR'
  validates_inclusion_of :currency, in: CURRENCIES, allow_blank: true

  serialize :thumbnail_status

  after_initialize lambda { |record|
    if record.attributes.key?('thumbnail_status')
      record.thumbnail_status ||= {}
    end
  }

  before_create lambda { |record|
    record.currency = DEFAULT_CURRENCY
    record.filled = 0
  }

  def time_present?
    time_minutes || time_hours
  end

  def is_accessible_for?(user)
    user.super_admin? ||
      user.is_admin_for?(self.library) ||
      shared_to?(user)
  end

  def shared_to?(user)
    if employment = user.employment_for(self.library)
      self.shares.where(['shares.user_id = ?', user.id]).find(:first)
    else
      false
    end
  end

  def authored_by?(_user)
    self.author == _user
  end

  def can_be_accessed_via_public_link_by_user?(user)
    self.public? ||
      (
        user.is_a?(User) &&
        (
          user.super_admin? ||
          user.is_admin_for?(self.library) ||
          self.authored_by?(user)
        )
      )
  end

  def shared_to_and_not_frozen?(user)
    shared_to?(user) && (self.public? || authored_by?(user))
  end

  def self.create_from_tempfile(filename, tempfile, content_type, library, by_user)
    filename = filename.gsub(/:/, '-')

    doc = DocumentFile.new.tap do |d|
      d.name         = filename
      d.size         = tempfile.stat.size
      d.content_type = content_type
      d.author       = by_user
      d.library      = library
      d.tempfile     = tempfile
      d.imported_at  = Time.zone.now
    end

    doc.save

    LogWorker.program library, 'manual_dropbox_upload', subject: by_user, _object: doc

    yield doc if block_given?

    doc.file_processing_after_upload

    doc
  end

  def replace_with(tempfile, new_name, new_content_type)
    Document.transaction do
      create_version(async: true)

      self.name                          = new_name
      self.size                          = tempfile.length
      self.content_type                  = new_content_type
      self.uploaded_to_remote_storage_at = nil
      self.thumbnail_status              = {}
      self.imported_at                   = Time.zone.now
      self.version += 1
      self.save

      self.tempfile = tempfile

      file_processing_after_upload
    end
  end

  # <DOCUMENT-FILE UPGRADING/DOWNGRADING>

  def set_many_to_many_assoc_and_check_upgrade(method_name, something)
    self.send method_name, something
    if upgrade_required?
      upgrade_to_document!
      @upgrade_to_document_happened = true # mainly for return_nothing_or_reload
    end
  end

  def set_projects(new_editable_projects_to_set)
    currect_readonly_projects = self.projects_added_by_document_amount

    new_projects = (new_editable_projects_to_set + currect_readonly_projects).uniq

    old_editable_projects_added_by_user = self.projects_added_by_user

    editable_projects_to_be_deleted = old_editable_projects_added_by_user - new_editable_projects_to_set

    editable_projects_will_be_deleted = !editable_projects_to_be_deleted.empty?

    set_many_to_many_assoc_and_check_upgrade :projects=, new_projects

    if editable_projects_will_be_deleted
      add_missing_readonly_projects
    end
  end

  def set_senders(_senders)
    set_many_to_many_assoc_and_check_upgrade :senders=, _senders
  end

  def set_recipients(_recipients)
    set_many_to_many_assoc_and_check_upgrade :recipients=, _recipients
  end

  def properties_for_document_present?
    self.document_date || self.projects.count > 0 || self.senders.count > 0 || self.recipients.count > 0 || self.category || self.document_amounts.size > 0 ||
      self.payments.size > 0
  end

  def upgrade_to_document
    self.type = 'Document'
    @upgrade_to_document_happened = true
  end

  def upgrade_required?
    properties_for_document_present? && self.type == 'DocumentFile'
  end

  def upgrade_to_document_if_needed
    if upgrade_required?
      upgrade_to_document
    end
  end

  def upgrade_to_document!
    upgrade_to_document
    save!
  end

  def upgrade_to_document_if_needed!
    if properties_for_document_present? && self.type == 'DocumentFile'
      upgrade_to_document!
    end
  end

  def downgrade_to_file!
    self.projects      = []
    self.senders       = []
    self.recipients    = []
    self.category      = nil
    self.document_date = nil
    self.currency      = nil
    self.document_amounts          = []
    self.total_amount_brutto       = 0
    self.total_amount_netto        = 0
    self.payments                  = []
    self.total_payment_date_amount = 0

    self.save
    DocumentBase.update_all('type=\'DocumentFile\'', "id=#{id}")
    DocumentBase.find(self.id)
  end

  # </DOCUMENT-FILE UPGRADING/DOWNGRADING>

  TIMEOUT_FOR_S3_PROCESSING = 0

  def main_file_already_uploaded?
    uploaded_to_remote_storage_at && (uploaded_to_remote_storage_at + TIMEOUT_FOR_S3_PROCESSING) < Time.zone.now
  end

  def projects_to_which_document_does_not_belong
    self.library.projects - self.projects
  end

  def senders_to_which_document_does_not_belong
    self.library.contacts - self.senders
  end

  def recipients_to_which_document_does_not_belong
    self.library.contacts - self.recipients
  end

  def file_paths_for_master_file(relative_application_local_root = nil)
    produce_file_paths_for_master_file(
      relative_application_local_root,
      id,
      version,
      name
    )
  end

  def file_processing_after_upload(index: true)
    FileHandling::LocalFileCache.new(FILE_CACHE_RELATIVE_APPLICATION_LOCAL_ROOT[:local]).copy_new_tempfile tempfile, file_paths_for_master_file_in_local_file_cache

    file_processing_after_upload = FileHandling::FileProcessingAfterUpload.new(self.id, index)

    file_processing_after_upload.run
  end

  # Badge related functionality

  def calculate_total_amount_brutto_and_total_amount_netto
    changed = false

    new_amount = self.document_amounts.pluck(:amount).compact.sum
    if self.total_amount_brutto != new_amount
      self.total_amount_brutto = new_amount
      changed = true
    end

    new_netto = self.document_amounts.pluck(:netto).compact.sum
    if new_netto != self.total_amount_netto
      self.total_amount_netto = new_netto
      changed = true
    end

    changed
  end

  def calculate_total_amount_brutto_and_total_amount_netto_and_save
    save if calculate_total_amount_brutto_and_total_amount_netto
  end

  def calculate_total_payment_date_amount
    new_value = self.payments.pluck(:amount).compact.sum
    if self.total_payment_date_amount != new_value
      self.total_payment_date_amount = new_value
      true
    else
      false
    end
  end

  def calculate_total_payment_date_amount_and_save
    save if calculate_total_payment_date_amount
  end

  ###  BOOKABLE  ###

  BOOKABLE = {
    0 => :not_bookable,
    1 => :bookable
  }

  ###  BOOKED  ###

  BOOKED = {
    0 => :not_booked,
    1 => :booked
  }

  ###  FILLED  ###

  FILLED = {
    0 => :not_filled,
    1 => :partially_filled,
    2 => :filled
  }

  def calculate_filled_not_filled
    counter = 0

    if self.recipients.count > 0
      counter += 1
    end

    if self.senders.count > 0
      counter += 1
    end

    if self.category
      counter += 1
    end

    if self.document_date
      counter += 1
    end

    self.filled = if counter == 0
      0
    elsif counter == 4
      2
    else
      1
    end
  end

  def calculate_filled_not_filled_and_save
    calculate_filled_not_filled
    save
  end

  ###  PAID  ###

  PAID = {
    0 => :no_amounts,
    1 => :overpaid,
    2 => :paid,
    3 => :not_paid,
    4 => :partially_paid
  }

  def check_booked
    self.booked = false unless self.bookable
    true
  end

  def calculate_paid_no_paid
    _total_payment_date_amount = self.total_payment_date_amount
    _total_amount_brutto       = self.total_amount_brutto

    _total_payment_date_amount = 0 if _total_payment_date_amount.nil?
    _total_amount_brutto       = 0 if _total_amount_brutto.nil?

    self.paid = if _total_amount_brutto.to_f == 0.0
      0 # no amount yet
    elsif  _total_payment_date_amount.to_f == 0.0 && _total_amount_brutto.to_f != 0.0
      3 # not paid
    elsif  _total_amount_brutto > 0 && _total_payment_date_amount > _total_amount_brutto
      1 # overpaid
    elsif  _total_amount_brutto < 0 && _total_payment_date_amount < _total_amount_brutto
      1 # overpaid credit note
    elsif _total_payment_date_amount == _total_amount_brutto
      2 # paid
    elsif _total_payment_date_amount.to_i == 0
      3 # not paid
    else
      4 # partially paid
    end
  end

  def assign_new_readonly_project(project, document_amount)
    project_id = project.is_a?(Numeric) ? project : project.id

    document_amount_id = document_amount.is_a?(Numeric) ? document_amount : document_amount.id

    self.documents_projects.create(project_id: project_id, document_amount_id: document_amount_id)
  end

  def find_missing_readonly_projects
    project_ids_of_document_amount_projects = Hash[
      * (self.document_amounts
          .map { |da| [da.project_id, da.id] }
          .reject { |project_id, _da_id| project_id.nil? }.flatten)
    ]

    if project_ids_of_document_amount_projects.empty?
      {}
    else
      this_doc_project_ids = self.documents_projects.pluck(:project_id).compact.uniq

      missing_ids = project_ids_of_document_amount_projects.keys - this_doc_project_ids

      Hash[
        *(missing_ids.map do|project_id|
          [project_id, project_ids_of_document_amount_projects[project_id]]
        end.flatten)
      ]

    end
  end

  def add_missing_readonly_projects
    find_missing_readonly_projects.each do |project_id, document_amount_id|
      assign_new_readonly_project(project_id, document_amount_id)
    end
  end

  def time
    if time_hours && time_minutes
      sprintf('%02d:%02d', time_hours, time_minutes)
    end
  end

  # for all versions of the file:
  # return all file_specific_path_fragment paths as string
  def all_paths_stored_remotely_of_all_versions_as_strings
    all_paths_stored_remotely_of_all_versions.map(&:file_specific_path_fragment)
  end

  def share_with_default_users
    share_to = lambda do |user_to_share_to, _auto_group_sharing = nil, _auto_user_sharing = false|
      if self.shared_to?(user_to_share_to)
        logger.info("automatic sharing for doc #{self.name}: already shared  with #{user_to_share_to.name}")
        nil
      else
        logger.info("automatic sharing for doc #{self.name}: sharing with #{user_to_share_to.name}")
        share = Share.share(author, user_to_share_to, self,
                            auto_group_sharing:  _auto_group_sharing, auto_user_sharing:  _auto_user_sharing)

        if SEND_NOTIFICATIONS_ABOUT_SHARES_CAUSED_BY_AUTOMATIC_SHARING
          FileSharedEventWorker.program_async_task(:share, self.library, self.author, user_to_share_to, self) # user based auto sharing
        end
        share
      end
    end

    if author && (author_employment = author.employment_for(library))
      author_employment.share_to_users.each do |user_to_share_to|
        share_to.(user_to_share_to, nil, true)
      end

      author_employment.auto_group_sharings.each do |auto_group_sharing|
        group_to_share_to = auto_group_sharing.group
        group_to_share_to.users.each do |user_to_share_to|
        share = share_to.(user_to_share_to, auto_group_sharing)
        end
      end
    end
  end

  protected

  def self.do_create_version(library_id, opts, file_content_id)
    doc_version = DocumentVersion.new

    opts.each do |key, value|
      doc_version.send("#{key}=", value)
    end

    doc_version.save

    if file_content_id
      fc = FileContent.find(file_content_id)
      fc.contentable = doc_version
      fc.save
    end

    Elastic::DocumentIndexer.new.index(doc_version, nil, library_id)
  end

  def create_version(async: false)
    opts = {
      name:                           self.name,
      public_name:                    self.public_name,
      size:                           self.size,
      content_type:                   self.content_type,
      replaced_at:                    Time.zone.now,
      version:                        self.version,
      uploaded_to_remote_storage_at:  self.uploaded_to_remote_storage_at,
      thumbnail_status:               self.thumbnail_status,
      created_at:                     self.version == 1 ? self.created_at : replaced_at_of_the_last_version,
      local_thumbnails:               self.local_thumbnails,
      local_secure_path_prefix:       self.local_secure_path_prefix,
      imported_at:                    self.imported_at,
      document_id:                    self.id
    }

    file_content_id = self.file_content ? self.file_content.id : nil

    if async
      DocumentVersionCreationWorker.perform_async(library_id, opts, file_content_id)
    else
      DocumentFile.do_create_version(library_id, opts, file_content_id)
    end
  end

  def set_version
    self.version ||= 1
  end

  # TODO: make sure this works if the previous version has not been found
  def replaced_at_of_the_last_version
    document_versions.where(version: self.version - 1).find(:first).replaced_at
  end

  # for all versions of the file:
  # return all FilePaths instances for files stored remotely
  def all_paths_stored_remotely_of_all_versions
    ([self] + self.document_versions).flat_map(&:produce_all_paths_stored_remotely)
  end

  def cleanup_on_deletion!
    all_file_paths = all_paths_stored_remotely_of_all_versions_as_strings

    @_category    = self.category.id if self.category
    @_projects    = self.projects.map(&:id)
    @_senders     = self.senders.map(&:id)
    @_recipients  = self.recipients.map(&:id)

    if CONCURRENT_DELETES
      FileCleanupOnDeletionWorker.perform_async all_file_paths, self.id, self.library_id, version
    else
      FileCleanupOnDeletionWorker.new.perform all_file_paths, self.id, self.library_id, version, false
    end
  end

  def cleanup_on_deletion_postmortem!
    if @_category
      DocumentCountAttributeWorker.perform_async(:category, [@_category])
    end

    if @_projects && @_projects.size > 0
      DocumentCountAttributeWorker.perform_async(:project, @_projects)
    end

    if @_senders && @_senders.size > 0
      DocumentCountAttributeWorker.perform_async(:contact, @_senders)
    end

    if @_recipients && @_recipients.size > 0
      DocumentCountAttributeWorker.perform_async(:contact, @_recipients)
    end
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
