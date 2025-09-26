# encoding: utf-8
# Changes introduced by the tag-like UI

# FROM:
# * single string => multiple strings
# * has_and_belongs_to_many :from
# * or no from

# TO:
# * single string => multiple strings
# * has_and_belongs_to_many :to
# * or no to

# PROJECT:
# * documents_projects.project_id => projects.code
# * multiple strings

# CATEGORY:
# * category_id => categories.code
# * multiple strings

# SQ Lifetime
#
# Build an SQ:
#     SavedQuery.build
#       -> set_filter_values
#
# Generate an ActiveRelation for an SQ:
#     active_relation_to_search_for_docs
#       -> add_conditions_for_projects
#       -> add_conditions_for_documents
#
# Generate HTTP params for an SQ:
#     to_params
#
# Re-bind the documents:
#      bind!
#        -> active_relation_to_search_for_docs
#        -> update_doc_shares_for_all_dynamic_shares

class SavedQuery < ActiveRecord::Base
  acts_as_ordered_taggable_on :category_tags

  attr_accessible :library_id, :date, :category_id, :from, :name, :owner, :project_id, :to, :version

  belongs_to :library, inverse_of: :saved_queries

  # <SQ CONDITIONS>
  has_and_belongs_to_many :projects
  has_and_belongs_to_many :categories
  has_and_belongs_to_many :tags, class_name: '::ActsAsTaggableOn::Tag'

  has_and_belongs_to_many :to_contacts,
                          class_name:              'Contact',
                          join_table:              'saved_queries_to_contacts',
                          association_foreign_key: 'contact_id'

  has_and_belongs_to_many :from_contacts,
                          class_name:              'Contact',
                          join_table:              'saved_queries_from_contacts',
                          association_foreign_key: 'contact_id'
  # </SQ CONDITIONS>

  # <BINDING AND SHARING RESULTS>
  has_many :saved_query_shares, inverse_of: :saved_query, dependent: :destroy

  has_many :shared_to_users,
           through: :saved_query_shares,
           source:  :user

  has_many :document_exceptions,
           inverse_of: :saved_query,
           dependent: :destroy

  has_and_belongs_to_many :documents,
                          class_name:              'DocumentBase',
                          join_table:              'documents_saved_queries',
                          association_foreign_key: 'document_id'

  # </BINDING AND SHARING RESULTS>

  has_one :hide_column_configuration, as: :column_configurable

  scope :ordered_by_last_accessed_at, order:  'saved_query_shares.last_accessed_at desc'

  validates_uniqueness_of :name, case_sensitive:  false, scope:  :library_id

  before_destroy :destroy_links_to_documents

  def destroy_links_to_documents
    # with many records this would be significantly faster than the built in AR mechanism
    ActiveRecord::Base.connection.execute %(
      DELETE FROM `documents_saved_queries` WHERE `documents_saved_queries`.`saved_query_id` = #{self.id};
        )
  end

  SIMPLE_SQ_FIELDS = {
    'public_name' => :public_name,
    'users.name'  => :owner,
    'reference'   => :reference
  }

  SIMPLE_SQ_FIELDS_REVERSED = SIMPLE_SQ_FIELDS.reverse

  BOOLEAN_SQ_FIELDS = {
    'bookable'                          => :bookable,
    'booked'                            => :booked,
    'explicit_deletion_request_present' => :explicit_deletion_request_present,
    'move_deletion_request_present'     => :move_deletion_request_present
  }

  BOOLEAN_SQ_FIELDS_REVERSED = BOOLEAN_SQ_FIELDS.reverse

  # <NEW>
  TAG_BASED_FIELDS = {
    'senders_documents.name'            => :from,
    'contacts.name'                     => :to,
    'projects.code'                     => :project,
    'categories.code'                   => :category,
    'filled'                            => :filled,
    'paid'                              => :paid,
    'tags.name'                         => :tag
  }

  SIMPLE_TAG_BASED_FIELDS_WITHOUT_ASSOCIATIONS = [:filled, :paid]

  TAG_BASED_FIELDS.values.each do |serialized_field|
    serialize serialized_field
  end

  TAG_BASED_FIELDS_REVERSED = TAG_BASED_FIELDS.reverse

  TAG_BASED_FIELDS_INFO = {
    from: {
      library_association:            :contacts,
      model:                          Contact,
      table:                          'contacts',
      sq_association:                 :from_contacts,
      none_flag:                      :or_no_from,
      label_method_for_objects:       :name,
      table_alias_in_resulting_query: 'senders_documents',
      join_in_resulting_query:        'left join documents_senders ON documents_senders.document_id = documents.id left join contacts senders_documents ON senders_documents.id = documents_senders.contact_id'
    },
    to: {
      library_association:            :contacts,
      model:                          Contact,
      table:                          'contacts',
      sq_association:                 :to_contacts,
      none_flag:                      :or_no_to,
      label_method_for_objects:       :name,
      table_alias_in_resulting_query: 'recipients_documents',
      join_in_resulting_query:        'left join documents_recipients ON documents_recipients.document_id = documents.id left join contacts recipients_documents ON recipients_documents.id = documents_recipients.contact_id'
    },
    project: {
      library_association:            :projects,
      model:                          Project,
      table:                          'projects',
      sq_association:                 :projects,
      none_flag:                      :or_no_project,
      label_method_for_objects:       :code,
      table_alias_in_resulting_query: 'projects',
      join_in_resulting_query:        'left join documents_projects ON documents_projects.document_id = documents.id left join projects ON documents_projects.project_id = projects.id'
    },
    category: {
      library_association:            :categories,
      model:                          Category,
      table:                          'categories',
      sq_association:                 :categories,
      none_flag:                      :or_no_category,
      label_method_for_objects:       :code,
      table_alias_in_resulting_query: 'categories',
      join_in_resulting_query:        'left join categories ON documents.category_id = categories.id'
    },
    tag: {
      library_association:            :owned_tags,
      table:                          'tags',
      sq_association:                 :tags,
      none_flag:                      :or_no_tag,
      label_method_for_objects:       :name,
      table_alias_in_resulting_query: 'tags',
      join_in_resulting_query:        'left join taggings ON taggings.taggable_id = documents.id and taggings.taggable_type = "DocumentBase" left join tags ON taggings.tag_id = tags.id'
    }
  }

  # </NEW>

  # <DATES>

  DATE_FIELDS = {
    'document_date' => {
      'fr' => :date_from,
      'to' => :date_to
    },
    'imported_at' => {
      'fr' => :imported_at_from,
      'to' => :imported_at_to
    }
  }

  CAST_TO_DATE_FIRST = ['imported_at']

  DATE_FIELDS_REVERSED = Hash[
    DATE_FIELDS.map { |k, v| [k, v.reverse] }
  ]

  DATE_FIELDS_SET = DATE_FIELDS.values.map(&:values).flatten.to_set

  # </DATES>

  # <RANGES>
  RANGE_FIELDS = {
    'size' => {
      'fr' => :size_from,
      'to' => :size_to
    },
    'total_amount_brutto' => {
      'fr' => :total_amount_brutto_from,
      'to' => :total_amount_brutto_to
    },
    'total_amount_netto' => {
      'fr' => :total_amount_netto_from,
      'to' => :total_amount_netto_to
    },
    'total_payment_date_amount' => {
      'fr' => :total_payment_date_amount_from,
      'to' => :total_payment_date_amount_to
    }
  }

  RANGE_FIELDS_REVERSED = Hash[
    RANGE_FIELDS.map { |k, v| [k, v.reverse] }
  ]

  RANGE_FIELDS_SET = RANGE_FIELDS.values.map(&:values).flatten.to_set

  # </RANGES>

  RANGE_AND_DATE_FIELDS = DATE_FIELDS.merge(RANGE_FIELDS)

  RANGE_AND_DATE_FIELDS_REVERSED = DATE_FIELDS_REVERSED.merge(RANGE_FIELDS_REVERSED)

  ALL_FIELDS_LIST = SIMPLE_SQ_FIELDS.values + BOOLEAN_SQ_FIELDS.values +
                    DATE_FIELDS.values.map(&:values).flatten + RANGE_FIELDS.values.map(&:values).flatten +
                    TAG_BASED_FIELDS_REVERSED.keys

  NULL = 'NULL'

  TRANSFORMERS = {
    'size' => ->(value) { value * 1024 }
  }

  # "document_date"=>{"fr"=>"2013-03-05", "to"=>"2013-03-09"},

  class << self
    def build(name, params, library, user)
      unless user.is_employed_at? library
        fail ArgumentError, "user #{user.id} #{user.name} is not related to library #{library.id} #{library.name}"
      end

      sq = self.new(version: 1)

      self.transaction do
        sq.library = library
        sq.name    = name

        sq.set_filter_values params

        sq.save

        SavedQueryShare.create(
          saved_query: sq,
          user: user,
          implicit: true,
          share_owner: user
        )
      end
      sq
    end
  end

  def set_filter_values(params)
    BOOLEAN_SQ_FIELDS.each do |param_field, field|
      v = params[param_field]
      self.send("#{field}=", nil)
      if v.is_a?(Array)
        case v[0]
        when 't'
          self.send("#{field}=", true)
        when 'f'
          self.send("#{field}=", false)
        end
      end
    end

    SIMPLE_SQ_FIELDS.each do |param_field, field|
      self.send("#{field}=", params[param_field])
    end

    TAG_BASED_FIELDS.each do |param_field, field|
      tag_list = TagListUtils.parse_filter_tag_list(params[param_field])

      if SIMPLE_TAG_BASED_FIELDS_WITHOUT_ASSOCIATIONS.index(field)

        self.send "#{field}=", (tag_list ? TagListUtils.take_ids_from_tag_list(tag_list) : [])

      else

        if tag_list
          terms, ids, none_flag = TagListUtils.extract_all(tag_list)

          self.send("#{field}=", terms)

          self.send("#{TAG_BASED_FIELDS_INFO[field][:none_flag]}=", none_flag)

          found_objects = if ids.size == 0
            []
          else

            active_relation = if library.global_attribute_scope
              TAG_BASED_FIELDS_INFO[field][:model]
            else
              library.send(TAG_BASED_FIELDS_INFO[field][:library_association])
            end

            active_relation
              .where("#{TAG_BASED_FIELDS_INFO[field][:table]}.id in (?)", ids)
              .all
          end

          self.send("#{TAG_BASED_FIELDS_INFO[field][:sq_association]}=", found_objects)
        else
          self.send("#{field}=", [])
          self.send("#{TAG_BASED_FIELDS_INFO[field][:sq_association]}=", [])
          self.send("#{TAG_BASED_FIELDS_INFO[field][:none_flag]}=", false)
        end

      end
    end

    RANGE_AND_DATE_FIELDS.each do |database_field, fields_hash|
      if params[database_field]
        fields_hash.each do |wg_param, sq_field_name|
          self.send("#{sq_field_name}=", params[database_field][wg_param])
        end
      else
        fields_hash.each do |_wg_param, sq_field_name|
          self.send("#{sq_field_name}=", nil)
        end
      end
    end
  end

  # active relation without the constraint of user access
  def active_relation_to_search_for_docs
    ar = DocumentBase.where('documents.library_id = ?', library.id)

    SIMPLE_SQ_FIELDS.each do |db_field, ar_method|
      unless send(ar_method).blank?
        ar = ar.where("#{db_field} like ? ", '%' + send(ar_method) + '%')
      end
    end

    BOOLEAN_SQ_FIELDS.each do |db_field, ar_method|
      val = self.send(ar_method)
      if val.nil?
      elsif val
        ar = ar.where("#{db_field} is true")
      else # false, not nil
        ar = ar.where("#{db_field} is false or #{db_field} is null")
      end
    end

    TAG_BASED_FIELDS_INFO.each do |key, data|
      if conditions = ConditionsGeneratorColumnTagLike.generate_conditions(
        complete_json_struct_for_tag_based_field(key),
        data[:table_alias_in_resulting_query],
        data[:label_method_for_objects],
        'like')
        ar = ar
             .joins(data[:join_in_resulting_query])
             .where(conditions)
      end
    end

    SIMPLE_TAG_BASED_FIELDS_WITHOUT_ASSOCIATIONS.each do |key|
      if conditions = ConditionsGeneratorColumnTagLike.generate_conditions(
        complete_json_struct_for_tag_based_field(key), 'documents', key.to_s, nil)

        ar = ar.where(conditions)
      end
    end

    RANGE_AND_DATE_FIELDS.each do |doc_db_field, struct|
      [['fr', '>='], ['to', '<=']].each do |key, operator|
        sq_field_value = send(struct[key])

        if sq_field_value
          field = CAST_TO_DATE_FIRST.index(doc_db_field) ? "cast(#{doc_db_field} as date)" : doc_db_field
          ar = ar.where("#{field} #{operator} ? ", transform_for_conditions(sq_field_value, doc_db_field))
        end
      end
    end

    ar.select('documents.id')
  end

  def transform_for_conditions(value, field)
    TRANSFORMERS[field] ? TRANSFORMERS[field].(value) : value

    # value
  end

  def complete_json_struct_for_tag_based_field(field)
    if SIMPLE_TAG_BASED_FIELDS_WITHOUT_ASSOCIATIONS.index(field)
      generate_tag_list_for_simple_tag_based_fields_without_associations(field).to_json
    else
      TagListUtils.all_to_json_tag_list(* gather_args_for_tag_utils(field))
    end
  end

  def complete_tag_list_for_tag_based_field(field)
    if SIMPLE_TAG_BASED_FIELDS_WITHOUT_ASSOCIATIONS.index(field)
      generate_tag_list_for_simple_tag_based_fields_without_associations(field)
    else
      TagListUtils.all_to_tag_list(* gather_args_for_tag_utils(field))
    end
  end

  def generate_tag_list_for_simple_tag_based_fields_without_associations(field)
    search_terms = self.send(field) || []
    search_terms.map { |f| [f, DocumentDecorator.some_code_to_label(f, field)._] }
  end

  def gather_args_for_tag_utils(field)
    terms = self.send(field) || []

    object = self.send(TAG_BASED_FIELDS_INFO[field][:sq_association]).to_a

    label_method_for_objects = TAG_BASED_FIELDS_INFO[field][:label_method_for_objects]

    none_flag = self.send(TAG_BASED_FIELDS_INFO[field][:none_flag])

    [terms, object, label_method_for_objects, none_flag]
  end

  def to_params
    sq_params = {}
    SIMPLE_SQ_FIELDS.each do |k, meth|
      if val = self.send(meth)
        sq_params[k] = val
      end
    end

    BOOLEAN_SQ_FIELDS.each do |k, meth|
      val = self.send(meth)
      if val.nil?
      elsif val
        sq_params[k] = ['t']
      else # false, not nil
        sq_params[k] = ['f']
      end
    end

    TAG_BASED_FIELDS.each do |k, field|
      sq_params[k] = complete_json_struct_for_tag_based_field(field)
    end

    RANGE_AND_DATE_FIELDS.each do |database_field, fields_hash|
      date_params = HashWithIndifferentAccess.new

      fields_hash.each do |k, meth|
        if val = self.send(meth)
          date_params[k] = val
        end
      end

      sq_params[database_field] = date_params unless date_params.empty?
    end

    { docs: { f: sq_params }, v: version }
  end

  def get_doc_ids_of_sq(sq_id)
    sql = "SELECT `documents_saved_queries`.`document_id` FROM `documents_saved_queries`  WHERE `documents_saved_queries`.`saved_query_id` = #{sq_id}"

    res = SavedQuery.connection.execute sql

    ids = Set.new

    res.each do |row|
      ids << row[0].to_i
    end
    ids.to_a
  end

  def intersect_ids(new_ids, current_ids)
    new_ids_set = new_ids.to_set
    current_ids_set = current_ids.to_set

    ids_to_delete = (current_ids_set - new_ids_set).to_a

    ids_to_add = (new_ids_set - current_ids_set).to_a

    [ids_to_delete, ids_to_add]
  end

  def delete_documents_from_sq(sq_id, ids_to_delete)
    ids_to_delete.each do |id_to_delete|
      sql = "DELETE FROM documents_saved_queries  WHERE documents_saved_queries.saved_query_id = #{sq_id} and documents_saved_queries.document_id = #{id_to_delete}"
      SavedQuery.connection.execute sql
    end
  end

  def add_documents_to_sq(sq_id, ids_to_add)
    sql = 'INSERT INTO documents_saved_queries (saved_query_id, document_id) VALUES ' +
          ids_to_add.map { |id_to_add| "(#{sq_id}, #{id_to_add})" }.join(',')

    SavedQuery.connection.execute sql
  end

  def update_document_ids(sq_id, new_ids)
    current_ids = get_doc_ids_of_sq(sq_id)

    ids_to_delete, ids_to_add = intersect_ids(new_ids, current_ids)

    unless ids_to_delete.empty?
      delete_documents_from_sq(sq_id, ids_to_delete)
    end

    unless ids_to_add.empty?
      add_documents_to_sq(sq_id, ids_to_add)
    end
  end

  def bind!(async_dynamic_shares: false)
    ids = active_relation_to_search_for_docs.find(:all).map(&:id)

    refreshed_bound_document_ids = (ids - self.exception_document_ids)

    update_document_ids(self.id, refreshed_bound_document_ids)

    self.count = refreshed_bound_document_ids.size

    save.tap do
      if async_dynamic_shares
        CountDocumentsForAllNonDynamicSharesWorker.perform_async(self.id)
      else
        count_documents_for_all_non_dynamic_shares
      end

      if has_dynamic_shares?
        if async_dynamic_shares
          UpdateDocSharesForAllDynamicSharesOfASavedQueryShareWorker.perform_async(self.id)
        else
          update_doc_shares_for_all_dynamic_shares
        end
      end
    end
  end

  def count_documents_for_all_non_dynamic_shares
    saved_query_shares.non_dynamic.each(&:count_documents!)
  end

  def update_doc_shares_for_all_dynamic_shares
    saved_query_shares.dynamic.each do |dynamic_sq_share|
      dynamic_sq_share.share_unshare_documents
      dynamic_sq_share.count_documents!
    end
  end

  def share_for(user)
    saved_query_shares.where(user_id: user.id).find(:first)
  end

  def shared_to?(user)
    share_for user
  end

  def has_a_share_owner?(user)
    saved_query_shares.where(['share_owner_id = ?', user.id]).find(:first)
  end

  def owned_by?(user)
    has_a_share_owner? user
  end

  def document_exceptions_present?
    count_of_excluded_documents > 0
  end

  def exception_document_ids
    self.document_exceptions.map(&:document_id)
  end

  def count_of_excluded_documents
    self.document_exceptions.count
  end

  def add_global_document_exception_for(doc)
    self.document_exceptions.create(document: doc)
  end

  def add_share_specific_document_exception_for(sq_share_receiver, doc)
    if sq_share = self.shared_to?(sq_share_receiver)
      sq_share.add_share_specific_document_exception_for(doc)
    end
  end

  def has_share_specific_document_exception_for?(sq_share_receiver, doc)
    if sq_share = self.shared_to?(sq_share_receiver)
      sq_share.has_share_specific_document_exception_for?(doc)
    end
  end

  def has_dynamic_shares?
    saved_query_shares.dynamic.size > 0
  end

  def update!(params)
    set_filter_values params
    self.version = self.version ? (self.version + 1) : 1
    save
  end

  def destroy_and_revoke_all_shares!(async = true)
    saved_query_shares.each do |saved_query_share|
      saved_query_share.revoke(async)

      SqShareRevokedMailWorker.perform_async(self.library.id, self.id, saved_query_share.user.id)
    end

    if self.hide_column_configuration
      self.hide_column_configuration.destroy
    end

    self.destroy
  end

  def inspect_for_event
    name
  end

  def count_documents
    self.count = self.documents.count
  end

  def category_tags_for_input_field
    self.category_tags.join(',')
  end

  def category_tags_present?
    self.category_tags.count > 0
  end
end

# == Schema Information
#
# Table name: saved_queries
#
#  id                                :integer          not null, primary key
#  name                              :string(255)
#  from                              :string(255)
#  to                                :string(255)
#  public_name                       :string(255)
#  date_from                         :date
#  date_to                           :date
#  owner                             :string(255)
#  library_id                        :integer
#  created_at                        :datetime         not null
#  updated_at                        :datetime         not null
#  or_no_project                     :boolean
#  or_no_category                    :boolean
#  version                           :integer
#  imported_at_from                  :date
#  imported_at_to                    :date
#  or_no_from                        :boolean
#  or_no_to                          :boolean
#  project                           :string(255)
#  category                          :string(255)
#  filled                            :string(255)
#  booked                            :boolean
#  paid                              :string(255)
#  count                             :integer
#  or_no_tag                         :boolean
#  tag                               :string(255)
#  reference                         :string(255)
#  size_from                         :decimal(10, 2)
#  size_to                           :decimal(10, 2)
#  total_amount_brutto_from          :decimal(10, 2)
#  total_amount_brutto_to            :decimal(10, 2)
#  total_amount_netto_from           :decimal(10, 2)
#  total_amount_netto_to             :decimal(10, 2)
#  total_payment_date_amount_from    :decimal(10, 2)
#  total_payment_date_amount_to      :decimal(10, 2)
#  bookable                          :boolean
#  explicit_deletion_request_present :boolean
#  move_deletion_request_present     :boolean
#
