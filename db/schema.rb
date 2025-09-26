# encoding: UTF-8
# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# Note that this schema.rb definition is the authoritative source for your
# database schema. If you need to create the application database on another
# system, you should be using db:schema:load, not running all the migrations
# from scratch. The latter is a flawed and unsustainable approach (the more migrations
# you'll amass, the slower it'll run and the greater likelihood for issues).
#
# It's strongly recommended to check this file into your version control system.

ActiveRecord::Schema.define(:version => 20150815090551) do

  create_table "addresses", :force => true do |t|
    t.string   "tag"
    t.string   "street"
    t.string   "number"
    t.string   "postcode"
    t.string   "place"
    t.string   "country"
    t.integer  "locatable_id"
    t.string   "locatable_type"
    t.datetime "created_at",     :null => false
    t.datetime "updated_at",     :null => false
  end

  add_index "addresses", ["locatable_type", "locatable_id"], :name => "index_addresses_on_locatable_type_and_locatable_id"

  create_table "auto_group_sharings", :force => true do |t|
    t.integer "employment_id"
    t.integer "group_id"
  end

  add_index "auto_group_sharings", ["employment_id", "group_id"], :name => "index_auto_group_sharings_on_employment_id_and_group_id"
  add_index "auto_group_sharings", ["employment_id"], :name => "index_auto_group_sharings_on_employment_id"
  add_index "auto_group_sharings", ["group_id"], :name => "index_auto_group_sharings_on_group_id"

  create_table "auto_user_sharings", :force => true do |t|
    t.integer "employment_id"
    t.integer "share_to_employment_id"
  end

  add_index "auto_user_sharings", ["employment_id"], :name => "index_auto_user_sharings_on_employment_id"
  add_index "auto_user_sharings", ["share_to_employment_id"], :name => "index_auto_user_sharings_on_share_to_employment_id"

  create_table "categories", :force => true do |t|
    t.string   "name"
    t.integer  "library_id"
    t.datetime "created_at",                    :null => false
    t.datetime "updated_at",                    :null => false
    t.string   "code"
    t.string   "description"
    t.text     "note"
    t.datetime "deleted_at"
    t.integer  "document_count", :default => 0
  end

  add_index "categories", ["library_id"], :name => "index_document_types_on_library_id"

  create_table "categories_saved_queries", :id => false, :force => true do |t|
    t.integer "category_id"
    t.integer "saved_query_id"
  end

  add_index "categories_saved_queries", ["category_id", "saved_query_id"], :name => "doc_types_sq"

  create_table "contacts", :force => true do |t|
    t.string   "first_name"
    t.string   "last_name"
    t.string   "middle_name"
    t.integer  "library_id"
    t.datetime "created_at",                               :null => false
    t.datetime "updated_at",                               :null => false
    t.string   "name"
    t.string   "title"
    t.text     "note"
    t.string   "thumbnail_key"
    t.datetime "deleted_at"
    t.string   "company_name"
    t.string   "legacy_id"
    t.integer  "document_senders_count",    :default => 0
    t.integer  "document_recipients_count", :default => 0
  end

  add_index "contacts", ["legacy_id"], :name => "index_contacts_on_legacy_id"
  add_index "contacts", ["library_id"], :name => "index_contacts_on_library_id"
  add_index "contacts", ["name"], :name => "index_contacts_on_name"

  create_table "copy_document_tasks", :force => true do |t|
    t.integer  "copy_task_id"
    t.integer  "document_id"
    t.datetime "started_at"
    t.datetime "finished_at"
    t.integer  "target_doc_id"
  end

  add_index "copy_document_tasks", ["copy_task_id"], :name => "index_copy_document_tasks_on_copy_task_id"
  add_index "copy_document_tasks", ["document_id"], :name => "index_copy_document_tasks_on_document_id"

  create_table "copy_tasks", :force => true do |t|
    t.boolean  "move"
    t.integer  "user_id"
    t.integer  "from_library_id"
    t.integer  "to_library_id"
    t.datetime "started_at"
    t.datetime "finished_at"
    t.datetime "created_at",      :null => false
    t.datetime "updated_at",      :null => false
  end

  add_index "copy_tasks", ["from_library_id"], :name => "index_copy_tasks_on_from_library_id"
  add_index "copy_tasks", ["to_library_id"], :name => "index_copy_tasks_on_to_library_id"
  add_index "copy_tasks", ["user_id"], :name => "index_copy_tasks_on_user_id"

  create_table "deletion_requests", :force => true do |t|
    t.integer  "document_id"
    t.integer  "user_id"
    t.datetime "created_at"
    t.boolean  "caused_by_move"
  end

  add_index "deletion_requests", ["document_id"], :name => "index_deletion_requests_on_document_id"
  add_index "deletion_requests", ["user_id"], :name => "index_deletion_requests_on_user_id"

  create_table "document_amounts", :force => true do |t|
    t.decimal  "amount",      :precision => 10, :scale => 2
    t.integer  "vat"
    t.decimal  "netto",       :precision => 10, :scale => 2
    t.integer  "project_id"
    t.string   "description"
    t.string   "note"
    t.integer  "document_id"
    t.datetime "created_at",                                 :null => false
    t.datetime "updated_at",                                 :null => false
  end

  create_table "document_exceptions", :force => true do |t|
    t.integer "saved_query_id"
    t.integer "document_id"
  end

  add_index "document_exceptions", ["document_id"], :name => "index_document_exceptions_on_document_id"
  add_index "document_exceptions", ["saved_query_id"], :name => "index_document_exceptions_on_saved_query_id"

  create_table "document_links", :force => true do |t|
    t.integer  "target_document_id"
    t.integer  "source_document_id"
    t.text     "comment"
    t.datetime "created_at",         :null => false
    t.datetime "updated_at",         :null => false
    t.text     "reverse_comment"
  end

  add_index "document_links", ["source_document_id"], :name => "index_document_links_on_source_document_id"
  add_index "document_links", ["target_document_id"], :name => "index_document_links_on_target_document_id"

  create_table "document_versions", :force => true do |t|
    t.string   "name"
    t.integer  "size"
    t.string   "content_type"
    t.integer  "version"
    t.datetime "created_at"
    t.datetime "replaced_at"
    t.integer  "document_id"
    t.datetime "uploaded_to_remote_storage_at"
    t.string   "thumbnail_status"
    t.boolean  "local_thumbnails"
    t.string   "local_secure_path_prefix"
    t.string   "public_name"
    t.datetime "imported_at"
    t.boolean  "booked"
    t.string   "dropbox_link"
    t.datetime "last_indexed_at"
    t.boolean  "body_of_document_indexed"
  end

  add_index "document_versions", ["document_id"], :name => "index_document_versions_on_document_id"
  add_index "document_versions", ["version"], :name => "index_document_versions_on_version"

  create_table "documents", :force => true do |t|
    t.string   "name"
    t.integer  "size"
    t.string   "content_type"
    t.integer  "author_id"
    t.integer  "library_id"
    t.datetime "created_at",                                                                         :null => false
    t.datetime "updated_at",                                                                         :null => false
    t.integer  "category_id"
    t.date     "document_date"
    t.integer  "version"
    t.string   "type"
    t.boolean  "public",                                                           :default => true
    t.string   "currency"
    t.string   "public_name"
    t.datetime "uploaded_to_remote_storage_at"
    t.string   "thumbnail_status"
    t.integer  "time_hours"
    t.integer  "time_minutes"
    t.date     "delivery_date"
    t.string   "reference"
    t.string   "booking_reference"
    t.boolean  "local_thumbnails"
    t.string   "local_secure_path_prefix"
    t.datetime "imported_at"
    t.boolean  "booked"
    t.string   "dropbox_link"
    t.decimal  "total_payment_date_amount",         :precision => 10, :scale => 2
    t.decimal  "total_amount_brutto",               :precision => 10, :scale => 2
    t.decimal  "total_amount_netto",                :precision => 10, :scale => 2
    t.string   "secret_access_code"
    t.integer  "paid"
    t.integer  "filled"
    t.datetime "last_indexed_at"
    t.datetime "processing_finished_at"
    t.boolean  "body_of_document_indexed"
    t.boolean  "bookable"
    t.boolean  "explicit_deletion_request_present"
    t.boolean  "move_deletion_request_present"
  end

  add_index "documents", ["author_id"], :name => "index_documents_on_author_id"
  add_index "documents", ["category_id"], :name => "index_documents_on_document_type_id"
  add_index "documents", ["library_id"], :name => "index_documents_on_library_id"
  add_index "documents", ["type"], :name => "index_documents_on_type"

  create_table "documents_projects", :force => true do |t|
    t.integer "document_id"
    t.integer "project_id"
    t.integer "document_amount_id"
  end

  add_index "documents_projects", ["document_id"], :name => "index_documents_projects_on_document_id"
  add_index "documents_projects", ["project_id"], :name => "index_documents_projects_on_project_id"

  create_table "documents_recipients", :id => false, :force => true do |t|
    t.integer "document_id"
    t.integer "contact_id"
  end

  add_index "documents_recipients", ["contact_id"], :name => "index_documents_recipients_on_contact_id"
  add_index "documents_recipients", ["document_id"], :name => "index_documents_recipients_on_document_id"

  create_table "documents_saved_queries", :id => false, :force => true do |t|
    t.integer "document_id"
    t.integer "saved_query_id"
  end

  add_index "documents_saved_queries", ["document_id", "saved_query_id"], :name => "index_documents_saved_queries_on_document_id_and_saved_query_id"

  create_table "documents_senders", :id => false, :force => true do |t|
    t.integer "document_id"
    t.integer "contact_id"
  end

  add_index "documents_senders", ["contact_id"], :name => "index_documents_senders_on_contact_id"
  add_index "documents_senders", ["document_id"], :name => "index_documents_senders_on_document_id"

  create_table "dropbox_accounts", :force => true do |t|
    t.integer  "user_id"
    t.string   "access_token"
    t.string   "dropbox_user_id"
    t.boolean  "access_token_invalid"
    t.datetime "created_at",           :null => false
    t.datetime "updated_at",           :null => false
  end

  create_table "dropbox_auto_imported_files", :force => true do |t|
    t.integer  "dropbox_auto_import_id"
    t.integer  "document_id"
    t.string   "name"
    t.string   "path"
    t.integer  "library_id"
    t.datetime "created_at",             :null => false
    t.datetime "updated_at",             :null => false
  end

  create_table "dropbox_auto_imports", :force => true do |t|
    t.integer  "dropbox_account_id"
    t.datetime "created_at",         :null => false
    t.datetime "updated_at",         :null => false
  end

  create_table "dropbox_manual_imports", :force => true do |t|
    t.integer  "user_id"
    t.text     "state"
    t.text     "struct",     :limit => 2147483647
    t.integer  "library_id"
    t.datetime "created_at",                       :null => false
    t.datetime "updated_at",                       :null => false
  end

  create_table "emails", :force => true do |t|
    t.string   "email"
    t.integer  "emailable_id"
    t.string   "emailable_type"
    t.datetime "created_at",     :null => false
    t.datetime "updated_at",     :null => false
  end

  add_index "emails", ["email"], :name => "index_emails_on_email"
  add_index "emails", ["emailable_type", "emailable_id"], :name => "index_emails_on_emailable_type_and_emailable_id"

  create_table "employments", :force => true do |t|
    t.integer "user_id"
    t.integer "library_id"
    t.integer "status"
    t.integer "role"
    t.boolean "qa_visible"
    t.boolean "filters_visible"
  end

  add_index "employments", ["library_id"], :name => "index_employments_on_company_id"
  add_index "employments", ["role"], :name => "index_employments_on_role"
  add_index "employments", ["status"], :name => "index_employments_on_status"
  add_index "employments", ["user_id"], :name => "index_employments_on_user_id"

  create_table "events", :force => true do |t|
    t.datetime "created_at"
    t.string   "action"
    t.integer  "library_id"
    t.string   "library_name"
    t.string   "subject_type"
    t.integer  "subject_id"
    t.string   "subject_type_copy"
    t.string   "subject_description"
    t.string   "_object_type"
    t.integer  "_object_id"
    t.string   "_object_type_copy"
    t.string   "_object_description"
    t.string   "recipient_type"
    t.integer  "recipient_id"
    t.string   "recipient_type_copy"
    t.string   "recipient_description"
    t.string   "cause_type"
    t.integer  "cause_id"
    t.string   "cause_type_copy"
    t.string   "cause_description"
  end

  add_index "events", ["_object_id"], :name => "index_events_on__object_id"
  add_index "events", ["_object_type"], :name => "index_events_on__object_type"
  add_index "events", ["action"], :name => "index_events_on_action"
  add_index "events", ["cause_id"], :name => "index_events_on_cause_id"
  add_index "events", ["cause_type"], :name => "index_events_on_cause_type"
  add_index "events", ["library_id"], :name => "index_events_on_library_id"
  add_index "events", ["recipient_id"], :name => "index_events_on_recipient_id"
  add_index "events", ["recipient_type"], :name => "index_events_on_recipient_type"
  add_index "events", ["subject_id"], :name => "index_events_on_subject_id"
  add_index "events", ["subject_type"], :name => "index_events_on_subject_type"

  create_table "file_contents", :force => true do |t|
    t.binary  "content",          :limit => 16777215
    t.integer "contentable_id"
    t.string  "contentable_type"
  end

  add_index "file_contents", ["contentable_id", "contentable_type"], :name => "index_file_contents_on_contentable_id_and_contentable_type"

  create_table "grid_states", :force => true do |t|
    t.integer  "employment_id"
    t.text     "fullpath"
    t.string   "fullpath_hash"
    t.text     "sql",                     :limit => 2147483647
    t.string   "sql_hash"
    t.text     "ids",                     :limit => 2147483647
    t.string   "ids_hash"
    t.datetime "last_accessed_at"
    t.datetime "created_at",                                    :null => false
    t.datetime "updated_at",                                    :null => false
    t.integer  "last_viewed_document_id"
  end

  add_index "grid_states", ["employment_id"], :name => "index_grid_states_on_employment_id"
  add_index "grid_states", ["fullpath_hash"], :name => "index_grid_states_on_fullpath_hash"
  add_index "grid_states", ["ids_hash"], :name => "index_grid_states_on_ids_hash"
  add_index "grid_states", ["sql_hash"], :name => "index_grid_states_on_sql_hash"

  create_table "groups", :force => true do |t|
    t.string   "name"
    t.integer  "library_id"
    t.datetime "created_at", :null => false
    t.datetime "updated_at", :null => false
  end

  add_index "groups", ["library_id"], :name => "index_groups_on_library_id"

  create_table "groups_users", :id => false, :force => true do |t|
    t.integer "group_id"
    t.integer "user_id"
  end

  add_index "groups_users", ["group_id"], :name => "index_groups_users_on_group_id"
  add_index "groups_users", ["user_id"], :name => "index_groups_users_on_user_id"

  create_table "hide_column_configurations", :force => true do |t|
    t.string  "column_configurable_type"
    t.integer "column_configurable_id"
    t.integer "library_id"
    t.boolean "hide_sender"
    t.boolean "hide_recipient"
    t.boolean "hide_public_name"
    t.boolean "hide_document_date"
    t.boolean "hide_project"
    t.boolean "hide_category"
    t.boolean "hide_imported_at"
    t.boolean "hide_secret_access_code"
    t.boolean "hide_uploader"
    t.boolean "hide_filled"
    t.boolean "hide_paid"
    t.boolean "hide_booked"
    t.boolean "hide_tag"
    t.boolean "hide_reference"
    t.boolean "hide_size"
    t.boolean "hide_total_amount_brutto"
    t.boolean "hide_total_amount_netto"
    t.boolean "hide_total_payment_date_amount"
    t.boolean "hide_bookable"
    t.boolean "hide_explicit_deletion_request_present"
    t.boolean "hide_move_deletion_request_present"
  end

  add_index "hide_column_configurations", ["column_configurable_type", "column_configurable_id"], :name => "idx_hcc_type_id"
  add_index "hide_column_configurations", ["column_configurable_type"], :name => "idx_hcc_type"
  add_index "hide_column_configurations", ["library_id"], :name => "idx_hcc_library"

  create_table "invitations", :force => true do |t|
    t.string   "code"
    t.string   "name"
    t.string   "email"
    t.integer  "invited_by_id"
    t.integer  "invitee_id"
    t.datetime "arrived_to_site_at"
    t.datetime "completed_at"
    t.datetime "created_at",         :null => false
    t.datetime "updated_at",         :null => false
    t.datetime "deleted_at"
    t.integer  "library_id"
    t.integer  "role"
  end

  add_index "invitations", ["code"], :name => "index_invitations_on_code"
  add_index "invitations", ["invited_by_id"], :name => "index_invitations_on_invited_by_id"
  add_index "invitations", ["invitee_id"], :name => "index_invitations_on_invitee_id"
  add_index "invitations", ["library_id"], :name => "index_invitations_on_library_id"

  create_table "libraries", :force => true do |t|
    t.string   "code"
    t.string   "name"
    t.datetime "created_at",             :null => false
    t.datetime "updated_at",             :null => false
    t.string   "vat"
    t.string   "id_number"
    t.datetime "indexing_setup"
    t.boolean  "global_attribute_scope"
  end

  add_index "libraries", ["vat"], :name => "index_companies_on_vat"

  create_table "payment_types", :force => true do |t|
    t.string   "name"
    t.integer  "library_id"
    t.datetime "created_at", :null => false
    t.datetime "updated_at", :null => false
  end

  add_index "payment_types", ["library_id"], :name => "index_payment_types_on_library_id"

  create_table "payments", :force => true do |t|
    t.integer  "payment_type_id"
    t.date     "paid_on"
    t.decimal  "amount",          :precision => 8, :scale => 2
    t.string   "note"
    t.integer  "document_id"
    t.datetime "created_at",                                    :null => false
    t.datetime "updated_at",                                    :null => false
    t.integer  "contact_id"
  end

  add_index "payments", ["document_id"], :name => "index_payments_on_document_id"
  add_index "payments", ["payment_type_id"], :name => "index_payments_on_payment_type_id"

  create_table "positions", :force => true do |t|
    t.string   "code"
    t.string   "name"
    t.text     "text"
    t.text     "note"
    t.datetime "created_at", :null => false
    t.datetime "updated_at", :null => false
  end

  create_table "projects", :force => true do |t|
    t.string   "name"
    t.integer  "library_id"
    t.datetime "created_at",                    :null => false
    t.datetime "updated_at",                    :null => false
    t.string   "code"
    t.string   "description"
    t.text     "note"
    t.integer  "contact_id"
    t.datetime "deleted_at"
    t.string   "legacy_id"
    t.integer  "document_count", :default => 0
  end

  add_index "projects", ["contact_id"], :name => "index_projects_on_contact_id"
  add_index "projects", ["legacy_id"], :name => "index_projects_on_legacy_id"
  add_index "projects", ["library_id"], :name => "index_projects_on_library_id"

  create_table "projects_saved_queries", :id => false, :force => true do |t|
    t.integer "project_id"
    t.integer "saved_query_id"
  end

  add_index "projects_saved_queries", ["project_id", "saved_query_id"], :name => "index_projects_saved_queries_on_project_id_and_saved_query_id"

  create_table "saved_queries", :force => true do |t|
    t.string   "name"
    t.string   "from"
    t.string   "to"
    t.string   "public_name"
    t.date     "date_from"
    t.date     "date_to"
    t.string   "owner"
    t.integer  "library_id"
    t.datetime "created_at",                                                       :null => false
    t.datetime "updated_at",                                                       :null => false
    t.boolean  "or_no_project"
    t.boolean  "or_no_category"
    t.integer  "version"
    t.date     "imported_at_from"
    t.date     "imported_at_to"
    t.boolean  "or_no_from"
    t.boolean  "or_no_to"
    t.string   "project"
    t.string   "category"
    t.string   "filled"
    t.boolean  "booked"
    t.string   "paid"
    t.integer  "count"
    t.boolean  "or_no_tag"
    t.string   "tag"
    t.string   "reference"
    t.decimal  "size_from",                         :precision => 10, :scale => 2
    t.decimal  "size_to",                           :precision => 10, :scale => 2
    t.decimal  "total_amount_brutto_from",          :precision => 10, :scale => 2
    t.decimal  "total_amount_brutto_to",            :precision => 10, :scale => 2
    t.decimal  "total_amount_netto_from",           :precision => 10, :scale => 2
    t.decimal  "total_amount_netto_to",             :precision => 10, :scale => 2
    t.decimal  "total_payment_date_amount_from",    :precision => 10, :scale => 2
    t.decimal  "total_payment_date_amount_to",      :precision => 10, :scale => 2
    t.boolean  "bookable"
    t.boolean  "explicit_deletion_request_present"
    t.boolean  "move_deletion_request_present"
  end

  add_index "saved_queries", ["library_id"], :name => "index_saved_queries_on_company_id"

  create_table "saved_queries_from_contacts", :id => false, :force => true do |t|
    t.integer "contact_id"
    t.integer "saved_query_id"
  end

  add_index "saved_queries_from_contacts", ["contact_id", "saved_query_id"], :name => "sqs_from_index"
  add_index "saved_queries_from_contacts", ["contact_id"], :name => "index_saved_queries_from_contacts_on_contact_id"
  add_index "saved_queries_from_contacts", ["saved_query_id"], :name => "index_saved_queries_from_contacts_on_saved_query_id"

  create_table "saved_queries_tags", :id => false, :force => true do |t|
    t.integer "tag_id"
    t.integer "saved_query_id"
  end

  create_table "saved_queries_to_contacts", :id => false, :force => true do |t|
    t.integer "contact_id"
    t.integer "saved_query_id"
  end

  add_index "saved_queries_to_contacts", ["contact_id", "saved_query_id"], :name => "sqs_to_index"
  add_index "saved_queries_to_contacts", ["contact_id"], :name => "index_saved_queries_to_contacts_on_contact_id"
  add_index "saved_queries_to_contacts", ["saved_query_id"], :name => "index_saved_queries_to_contacts_on_saved_query_id"

  create_table "saved_query_shares", :force => true do |t|
    t.text     "message"
    t.boolean  "implicit"
    t.integer  "saved_query_id"
    t.integer  "share_owner_id"
    t.integer  "user_id"
    t.datetime "created_at",                    :null => false
    t.datetime "updated_at",                    :null => false
    t.datetime "last_accessed_at"
    t.boolean  "quick_access"
    t.boolean  "dynamic"
    t.boolean  "ad_hoc"
    t.string   "ad_hoc_code"
    t.datetime "sharing_unsharing_in_progress"
    t.integer  "count"
  end

  add_index "saved_query_shares", ["saved_query_id"], :name => "index_saved_query_shares_on_saved_query_id"
  add_index "saved_query_shares", ["share_owner_id"], :name => "index_saved_query_shares_on_share_owner_id"
  add_index "saved_query_shares", ["user_id"], :name => "index_saved_query_shares_on_user_id"

  create_table "shares", :force => true do |t|
    t.integer  "document_id"
    t.integer  "user_id"
    t.integer  "share_owner_id"
    t.text     "message"
    t.boolean  "implicit",                     :default => false
    t.datetime "created_at",                                      :null => false
    t.datetime "updated_at",                                      :null => false
    t.integer  "auto_group_sharing_id"
    t.boolean  "auto_user_sharing",            :default => false
    t.boolean  "ad_hoc",                       :default => false
    t.string   "ad_hoc_code"
    t.integer  "dynamic_saved_query_share_id"
  end

  add_index "shares", ["ad_hoc"], :name => "index_shares_on_ad_hoc"
  add_index "shares", ["auto_group_sharing_id"], :name => "index_shares_on_auto_group_sharing_id"
  add_index "shares", ["document_id"], :name => "index_shares_on_document_id"
  add_index "shares", ["dynamic_saved_query_share_id"], :name => "index_shares_on_dynamic_saved_query_share_id"
  add_index "shares", ["implicit"], :name => "index_shares_on_implicit"
  add_index "shares", ["share_owner_id"], :name => "index_shares_on_share_owner_id"
  add_index "shares", ["user_id"], :name => "index_shares_on_user_id"

  create_table "sq_share_based_document_exceptions", :force => true do |t|
    t.integer "saved_query_share_id"
    t.integer "document_id"
  end

  add_index "sq_share_based_document_exceptions", ["document_id"], :name => "index_sq_share_based_document_exceptions_on_document_id"
  add_index "sq_share_based_document_exceptions", ["saved_query_share_id"], :name => "index_sq_share_based_document_exceptions_on_saved_query_share_id"

  create_table "taggings", :force => true do |t|
    t.integer  "tag_id"
    t.integer  "taggable_id"
    t.string   "taggable_type"
    t.integer  "tagger_id"
    t.string   "tagger_type"
    t.string   "context",       :limit => 128
    t.datetime "created_at"
  end

  add_index "taggings", ["tag_id"], :name => "index_taggings_on_tag_id"
  add_index "taggings", ["taggable_id", "taggable_type", "context"], :name => "index_taggings_on_taggable_id_and_taggable_type_and_context"
  add_index "taggings", ["tagger_id", "tagger_type"], :name => "index_taggings_on_tagger_id_and_tagger_type"

  create_table "tags", :force => true do |t|
    t.string  "name"
    t.integer "taggings_count"
  end

  create_table "telephones", :force => true do |t|
    t.string   "tag"
    t.string   "number"
    t.integer  "callable_id"
    t.string   "callable_type"
    t.datetime "created_at",    :null => false
    t.datetime "updated_at",    :null => false
  end

  add_index "telephones", ["callable_type", "callable_id"], :name => "index_telephones_on_callable_type_and_callable_id"
  add_index "telephones", ["tag"], :name => "index_telephones_on_tag"

  create_table "users", :force => true do |t|
    t.string   "language"
    t.string   "name"
    t.boolean  "super_admin"
    t.integer  "position_id"
    t.string   "email",                     :default => "",    :null => false
    t.string   "encrypted_password",        :default => "",    :null => false
    t.string   "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer  "sign_in_count",             :default => 0
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string   "current_sign_in_ip"
    t.string   "last_sign_in_ip"
    t.string   "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "confirmation_sent_at"
    t.string   "unconfirmed_email"
    t.datetime "created_at",                                   :null => false
    t.datetime "updated_at",                                   :null => false
    t.text     "last_page_before_sign_out"
    t.boolean  "setup_done"
    t.boolean  "ad_hoc",                    :default => false
    t.integer  "last_library_id"
    t.string   "time_zone"
  end

  add_index "users", ["ad_hoc"], :name => "index_users_on_ad_hoc"
  add_index "users", ["email"], :name => "index_users_on_email"
  add_index "users", ["last_library_id"], :name => "index_users_on_last_library_id"
  add_index "users", ["position_id"], :name => "index_users_on_position_id"
  add_index "users", ["reset_password_token"], :name => "index_users_on_reset_password_token", :unique => true

  create_table "zip_request_download_files", :force => true do |t|
    t.integer  "zip_request_id"
    t.integer  "document_id"
    t.datetime "finished_at"
    t.string   "full_path_to_downloaded_file"
    t.integer  "version"
  end

  add_index "zip_request_download_files", ["zip_request_id"], :name => "index_zip_request_download_files_on_zip_request_id"

  create_table "zip_requests", :force => true do |t|
    t.integer  "library_id"
    t.integer  "recipient_id"
    t.text     "ids",                   :limit => 2147483647
    t.string   "_hash"
    t.datetime "finalizing_started_at"
    t.datetime "finished_at"
    t.datetime "email_sent_at"
    t.boolean  "failed"
    t.datetime "created_at",                                  :null => false
    t.datetime "updated_at",                                  :null => false
    t.integer  "size",                  :limit => 8
    t.string   "ids_hash"
    t.string   "versions_hash"
    t.datetime "last_downloaded_at"
    t.datetime "deleted_at"
  end

  add_index "zip_requests", ["_hash"], :name => "index_zip_requests_on__hash"
  add_index "zip_requests", ["ids_hash"], :name => "index_zip_requests_on_ids_hash"
  add_index "zip_requests", ["library_id"], :name => "index_zip_requests_on_library_id"
  add_index "zip_requests", ["recipient_id"], :name => "index_zip_requests_on_recipient_id"
  add_index "zip_requests", ["versions_hash"], :name => "index_zip_requests_on_versions_hash"

end
