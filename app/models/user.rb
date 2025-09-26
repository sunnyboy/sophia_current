# encoding: utf-8
class User < ActiveRecord::Base
  include UserSavedQueryRelatedCounting

  # --- Associations --- #

  has_one :dropbox_account, dependent: :destroy

  ### <DOCUMENTS AND SHARES> ###

  # Docs the user is the author of
  has_many :documents,
           inverse_of:   :author,
           class_name:   'DocumentBase',
           foreign_key:  'author_id'

  # Shares/docs the user receives
  has_many :shares, inverse_of: :user

  # TODO: a share should be linked to employment or have a direct link to library
  has_many :shares_with_documents_included,
           foreign_key: 'user_id',
           class_name:  'Share',
           include:     :document do
    def of_library(library)
      where(['documents.library_id = ?', library])
    end
  end

  has_many :shared_documents, through: :shares, source: :document

  # Shares/docs the user creates
  has_many :authored_shares,
           inverse_of: :share_owner,
           class_name: 'Share'
  ### </DOCUMENTS AND SHARES> ###

  ### <SAVED QUERIES> ###

  # All SQ shares, including received and authored SQ shares
  has_many :saved_query_shares, inverse_of: :user

  # All SQs, including received and authored SQ shares
  has_many :shared_saved_queries,
           through: :saved_query_shares,
           source:  :saved_query

  # All SQ shares, including received and authored SQ shares
  # but with eagerly loaded SQs
  has_many(:saved_query_shares_with_loaded_saved_queries,
           include: :saved_query,
           class_name: 'SavedQueryShare',
           foreign_key: 'user_id')

  # SQ shares, including received and authored SQ shares
  # with eagerly loaded SQs
  # with the `quick_access` flag
  has_many :quick_access_saved_query_shares_with_loaded_saved_queries,
           include: :saved_query,
           class_name: 'SavedQueryShare',
           conditions: 'saved_query_shares.quick_access = 1',
           foreign_key: 'user_id',
           inverse_of: :user

  # SQ shares of own queries
  has_many :implicit_shares_of_own_queries,
           class_name: 'SavedQueryShare',
           foreign_key: 'share_owner_id',
           conditions: 'saved_query_shares.implicit is true'
  # Own SQs
  has_many :own_queries,
           through: :implicit_shares_of_own_queries,
           source:  :saved_query  do
        def of_library(library)
          where(['saved_queries.library_id = ?', library.id])
        end
  end

  # Authored SQ shares (of own queries) to other people
  has_many :authored_shares,
           class_name: 'SavedQueryShare',
           foreign_key: 'share_owner_id',
           conditions: 'saved_query_shares.implicit is false or saved_query_shares.implicit is null' do
      def of_library(library)
        includes(:saved_query).where(['saved_queries.library_id = ?', library.id])
      end
  end

  # Received SQ shares from other people
  has_many :received_saved_query_shares,
           class_name: 'SavedQueryShare',
           foreign_key: 'user_id',
           dependent: :destroy,
           conditions: 'saved_query_shares.implicit is false or saved_query_shares.implicit is null' do
      def of_library(library)
        includes(:saved_query).where(['saved_queries.library_id = ?', library.id])
      end
  end

  ### </SAVED QUERIES> ###

  ### <COMPANIES> ###
  # user is part of libraries which can also be called libraries :)
  has_many :employments, inverse_of: :user, dependent: :destroy
  has_many :libraries, through: :employments

  has_many :administrative_employments,
           class_name:  'Employment',
           foreign_key: 'user_id',
           conditions:  ['employments.role = ?', Employment::ROLES[:admin]]

  has_many :administered_libraries, through: :administrative_employments, source: :library

  has_many :non_administrative_employments,
           class_name:  'Employment',
           foreign_key: 'user_id',
           conditions:  [
             'employments.role != ? and (employments.status != ? or employments.status is null)',
             Employment::ROLES[:admin], Employment::STATUSES[:paused]
           ]

  has_many :non_administered_libraries, through: :non_administrative_employments, source: :library

  belongs_to :last_library, class_name: 'Library'

  ### </COMPANIES> ###

  ### <not relevant for 0.0.1> ###
  has_many :accounts, inverse_of: :user
  belongs_to :position, inverse_of: :users
  ### </not relevant for 0.0.1> ###

  has_and_belongs_to_many :groups

  has_many :addresses,  as: :locatable, dependent: :destroy
  has_many :telephones, as: :callable,  dependent: :destroy

  ### <INVITATIONS>

  # authored invitations
  has_many :invitations, foreign_key: 'invited_by_id', inverse_of: :invited_by

  # received invitations
  has_many :invitations_received, foreign_key: 'invitee_id', inverse_of: :invitee, class_name: 'Invitation' do
    def of_library(library)
      where(['invitations.library_id = ?', library.id])
    end
  end

  ### </INVITATIONS>

  has_many :deletion_requests, dependent: :destroy, inverse_of: :user

  # --- Behaviours --- #

  # Include default devise modules. Others available are:
  # :token_authenticatable, :encryptable, , :lockable, :timeoutable and :omniauthable
  devise :database_authenticatable,
         :registerable,
         :recoverable,
         :rememberable,
         :trackable,
         :confirmable

  # <validatable> normally these are from validatable, I need to customize constraints on email so they are here:
  validates_presence_of :email
  validates_uniqueness_of :email,
                          allow_blank: true,
                          if:          :email_changed?,
                          scope:       :ad_hoc # ! That is what is custom!

  validates_format_of :email,
                      with:        Devise.email_regexp,
                      allow_blank: true,
                      if:          :email_changed?

  validates_presence_of :password, if: :new_record?
  validates_confirmation_of :password
  validates_length_of :password, within: Devise.password_length, allow_blank: true
  # </validatable>

  def self.find_for_authentication(conditions = {})
    conditions[:ad_hoc] = false
    super
  end

  accepts_nested_attributes_for :addresses,  allow_destroy:  true
  accepts_nested_attributes_for :telephones, allow_destroy:  true

  attr_accessible :email, :password, :password_confirmation, :remember_me, :name, :invitation,
                  :addresses_attributes, :telephones_attributes

  # --- Validations --- #

  validates_presence_of :name,  case_sensitive: false
  validates_presence_of :email, case_sensitive: false
  validates :email, email: true

  # --- Callbacks --- #

  after_create :assign_to_library_according_to_invitation
  after_create :finalize_invitation

  scope :non_ad_hoc, where('ad_hoc is false or ad_hoc is null')
  scope :ad_hoc,     where(ad_hoc: true)

  def invitation=(invitation_code)
    if invitation_code && new_record? && (invitation = Invitation.find_by_code(invitation_code))
      @invitation = invitation
    end
  end

  def invitation
    @invitation.try(:code)
  end

  def build_library(library_params)
    library = nil
    User.transaction do
      library = Library.new(library_params)

      library.save!

      Employment.create!(
        user:     self,
        library:  library,
        role:     Employment::ROLES[:admin]
      )
    end
    library.setup_library_search_index

    library
  rescue ActiveRecord::RecordInvalid
    library
  end

  # def active_for_authentication?
  #   super && active_employments_present?
  # end

  def active_employments_present?
    self.employments.active.count > 0
  end

  def is_xxx_for?(library, role)
    if employment = self.employments.where(library_id: library).find(:first)
      employment.role == Employment::ROLES[role]
    end
  end

  def is_admin_for?(library)
    super_admin? || is_xxx_for?(library, :admin)
  end

  def is_reader_for?(library)
    is_xxx_for?(library, :reader)
  end

  def is_editor_for?(library)
    is_xxx_for?(library, :editor)
  end

  def is_author_for?(library)
    is_xxx_for?(library, :author)
  end

  def is_collaborator_for?(library)
    is_xxx_for?(library, :collaborator)
  end

  def is_employed_at?(library)
    self.employments.where(library_id: library).find(:first)
  end

  def is_actively_employed_at?(library)
    self.employments.active.where(library_id: library).find(:first)
  end

  def employment_for(library)
    emp = if self.association(:employments).loaded?
      self.employments.detect { |e| e.library_id == library.id }
    else
      self.employments.where(library_id: library).first
    end

    if emp.nil? && super_admin?
      assign_to_library_without_checks(library, :super_admin)
    else
      emp
    end
  end

  def role_for(library)
    if super_admin?
      Employment::ROLES[:super_admin]
    elsif empl = employment_for(library)
      empl.role
    end
  end

  def role_name_for(library)
    if role = role_for(library)
      Employment::ROLES_REVERSED[role]
    end
  end

  def libraries_with_upload_permissions
    self.libraries.select do |library|
      Ability.new(self, library).can?(:upload_new_files, DocumentBase)
    end
  end

  def assign_to_library(library, with_role = :reader)
    self.employments.where(library_id: library).find(:first) ||
      assign_to_library_without_checks(library, with_role)
  end

  def assign_to_library_without_checks(library, role = :reader)
    Employment.create(library: library, user: self, role: Employment::ROLES[role])
  end

  def has_share_for?(doc)
    doc.shared_to?(self)
  end

  # Not used at the moment
  # Please do not remove
  def remove_from_library_on_zero_shares_for_ad_hoc_users
    if ad_hoc?
      employments.each do |emp|
        if emp.has_no_received_document_shares? && number_of_received_query_shares_for_library(emp.library) == 0
          emp.cleanup!
          emp.destroy
        end
      end
    end
  end

  # used with ah doc users. This one is global, see remove_from_library_on_zero_shares_for_ad_hoc_users
  # for a similar thing only on the library level
  def commit_suicide_if_lonely!
    reload

    if ad_hoc? && shares.count == 0 && received_saved_query_shares.count == 0
      self.invitations_received.each(&:destroy)
      destroy
    end
  end

  def try_to_copy_shares_if_ad_hoc_user_exists_with_the_same_email!
    if ad_hoc_user = User.ad_hoc.where(email: self.email).find(:first)

      logger.info("Found an existing ad-hoc user with the same email #{ad_hoc_user.email}")

      ad_hoc_user.libraries.each do |library|
        logger.info("Copying library access for #{library.name} from ad-hoc user #{ad_hoc_user.email}")

        assign_to_library(library)

        if self.invitations_received.for_library(library).size == 0
          invitation = Invitation.setup_dummy_invitation self, self, library
          invitation.finalize!(self)
        end
      end

      ad_hoc_user.shares.each do |share|
        logger.info("Copying share of #{share.document.name} from ad-hoc user #{ad_hoc_user.email}")

        Share.share(share.share_owner, self, share.document)
      end

      ad_hoc_user.saved_query_shares.each do |sq_share|
        logger.info("Copying SQ share of #{sq_share.saved_query.name} from ad-hoc user #{ad_hoc_user.email}")

        SavedQueryShare.share sq_share.share_owner, self, sq_share.saved_query,
                              message:  sq_share.message,
                              implicit: sq_share.implicit,
                              dynamic:  sq_share.dynamic
      end

      ad_hoc_user.deletion_requests.each do |deletion_request|
        logger.info("Copying deletion request for document #{deletion_request.document.id} from ad-hoc user #{ad_hoc_user.email}")

        deletion_request.user = self
        deletion_request.save
      end

      ad_hoc_user.reload

      ad_hoc_user.destroy

    end
  end

  ### SAVED_QUERIES ###

  def number_of_own_saved_queries_for_library(library)
    own_queries.of_library(library).count
  end

  def number_of_authored_query_shares_for_library(library)
    authored_shares.of_library(library).count
  end

  def number_of_received_query_shares_for_library(library)
    received_saved_query_shares.of_library(library).count
  end

  def maximum_number_of_own_saved_queries_for_library(library)
    maximum_number_of_xxx library, Role::MAXIMAL_NUMBER_OF_OWN_QUERIES
  end

  def maximum_number_of_authored_query_shares_for_library(library)
    maximum_number_of_xxx library, Role::MAXIMAL_NUMBER_OF_AUTHORED_QUERY_SHARES
  end

  def maximum_number_of_received_query_shares_for_library(library)
    maximum_number_of_xxx library, Role::MAXIMAL_NUMBER_OF_RECEIVED_QUERY_SHARES
  end

  def maximum_number_of_xxx(library, what)
    what[Employment::ROLES_REVERSED[role_for(library)]]
  end

  def self.create_or_find_ad_hoc_user(email, default_library, _invited_by)
    user = User.ad_hoc.where(email: email).find(:first)

    passwd = email[0..19]

    if user.nil?
      user = User.new(
        name:                  email,
        email:                 email,
        password:              passwd,
        password_confirmation: passwd
      )

      user.confirmed_at = Time.zone.now
      user.ad_hoc = true
      user.save!
    end

    user.assign_to_library(default_library)

    if user.invitations_received.for_library(default_library).count == 0
      inv = Invitation.setup_dummy_invitation user, _invited_by, default_library
      inv.invitee = user
      inv.save!
    end

    user
  end

  def inspect_for_event
    "#{name} #{email}" +
      (ad_hoc? ? ', ad hoc' : '')
  end

  protected

  def assign_to_library_according_to_invitation
    if @invitation
      assign_to_library(@invitation.library, Employment::ROLES_REVERSED[@invitation.role])
    end
  end

  def finalize_invitation
    if @invitation
      @invitation.finalize!(self)
    end
  end
end

# == Schema Information
#
# Table name: users
#
#  id                        :integer          not null, primary key
#  language                  :string(255)
#  name                      :string(255)
#  super_admin               :boolean
#  position_id               :integer
#  email                     :string(255)      default(""), not null
#  encrypted_password        :string(255)      default(""), not null
#  reset_password_token      :string(255)
#  reset_password_sent_at    :datetime
#  remember_created_at       :datetime
#  sign_in_count             :integer          default(0)
#  current_sign_in_at        :datetime
#  last_sign_in_at           :datetime
#  current_sign_in_ip        :string(255)
#  last_sign_in_ip           :string(255)
#  confirmation_token        :string(255)
#  confirmed_at              :datetime
#  confirmation_sent_at      :datetime
#  unconfirmed_email         :string(255)
#  created_at                :datetime         not null
#  updated_at                :datetime         not null
#  last_page_before_sign_out :text
#  setup_done                :boolean
#  ad_hoc                    :boolean          default(FALSE)
#  last_library_id           :integer
#  time_zone                 :string(255)
#
