# encoding: utf-8
class DocBulkEditsController < ApplicationController
  include Doc::UpdateDocCategoryMixin
  include Doc::SenderOrRecipientChangesMixin
  include Doc::UpdateDocProjectsMixin

  include DocBulkActionsMixin

  before_filter :authenticate_user_or_ad_hoc!

  def update
    authorize! :batch_edit_docs, DocumentBase

    bulk_action do |docs|
      bulk_edit(docs, params[:document], params[:on])
    end

    render json: { reload: true }
  end

  protected

  ACTIONS = [
    ['bookable',           :change_bookable,          :change_boolean_field, nil],
    ['booked',             :change_booked,            :change_boolean_field_if_bookable, nil],
    ['booking_reference',  :change_booking_reference, :change_simple_text_field_if_bookable, nil],
    ['categories_as_tags', :assign_categories,        :change_category_field, :preprocess_category_field],
    ['currency',           :change_currency,          :change_simple_text_field, nil],
    ['delivery_date',      :assign_delivery_dates,    :change_date_field, :preprocess_date_field],
    ['document_date',      :assign_document_dates,    :change_date_field, :preprocess_date_field],
    ['projects_as_tags',   :assign_projects,          :change_projects_field, :preprocess_projects_field],
    ['public',             :change_privacy,           :change_boolean_field, nil],
    ['recipients_as_tags', :assign_contacts,          :change_recipients_field, :preprocess_contacts_field],
    ['reference',          :change_reference,         :change_simple_text_field, nil],
    ['senders_as_tags',    :assign_contacts,          :change_senders_field, :preprocess_contacts_field],
    ['tag_list',           :assign_tags,              :change_tag_field, :preprocess_tag_input],
    ['time',               :change_time,              :change_time_field, :preprocess_time_field]
  ]

  def bulk_edit(docs, params, action_flags)
    requested_actions = ACTIONS.select { |f| action_flags[f[0]] == '1' }

    preprocessed_data = {}

    requested_actions.each do |action, _permission, _, preprocessor|
      if preprocessor
        preprocessed_data[action] = send(preprocessor, params[action])
      end
    end

    tags_changed = false

    docs.each do |doc|
      changed = false

      requested_actions.each do |action, permission, processor|
        if can?(permission, doc)
          if processor
            processing_result = send(processor, doc, action, params, preprocessed_data[action])

            if !changed && processing_result
              changed = true

              if !tags_changed && action == 'tag_list'
                tags_changed = true
              end
            end

          end
        end
      end

      if changed
        LogWorker.program @current_library, 'edit', subject: @current_user_or_adhoc, _object: doc
        doc.calculate_filled_not_filled
        doc.save
      end
    end

    if tags_changed
      TagsCleaner.clean
    end
  end

  # PREPROCESSORS

  def preprocess_date_field(params_data)
    if params_data
      BetterDateParsing.parse(params_data) do |date|
        return date
      end
    end
    nil
  end

  def preprocess_time_field(params_data)
    if params_data.blank?
      [nil,  nil]
    else
      time_tuple = DocumentTimeFormatter.parse(params_data)
      [time_tuple[0],  time_tuple[1]]
    end
  end

  def preprocess_tag_input(params_data)
    TagBatchEditingTools.process_tags_from_form(params_data)
  end

  def preprocess_contacts_field(params_data)
    if params_data && (list = TagListUtils.parse_filter_tag_list(params_data)) && !list.blank?

      ids_of_newly_requested_contacts = TagListUtils.take_ids_from_tag_list(list)

      ids_of_newly_requested_contacts, ids_of_newly_requested_contacts_to_be_deleted = ids_of_newly_requested_contacts.partition { |id| id > 0 }

      ids_of_newly_requested_contacts_to_be_deleted = ids_of_newly_requested_contacts_to_be_deleted.map(&:abs)

      contacts_table = Contact
        .where(
          'contacts.id in (?)',
          ids_of_newly_requested_contacts + ids_of_newly_requested_contacts_to_be_deleted
        )
        .all
        .index_by(&:id)

      DocumentCountAttributeWorker.perform_in(
        5,
        :contact,
        ids_of_newly_requested_contacts + ids_of_newly_requested_contacts_to_be_deleted
      )

      [ids_of_newly_requested_contacts, ids_of_newly_requested_contacts_to_be_deleted, contacts_table]

    end
  end

  def preprocess_projects_field(params_data)
    if params_data && (list = TagListUtils.parse_filter_tag_list(params_data)) && !list.blank?

      ids_of_newly_requested_projects = TagListUtils.take_ids_from_tag_list(list)

      ids_of_newly_requested_projects, ids_of_newly_requested_projects_to_be_deleted = ids_of_newly_requested_projects.partition { |id| id > 0 }

      ids_of_newly_requested_projects_to_be_deleted = ids_of_newly_requested_projects_to_be_deleted.map(&:abs)

      all_ids = ids_of_newly_requested_projects + ids_of_newly_requested_projects_to_be_deleted

      projects_table = Project
                        .where(
                          'projects.id in (?)',
                          all_ids
                        )
                        .all
                        .index_by(&:id)

      DocumentCountAttributeWorker.perform_in(5, :project, all_ids)

      [ids_of_newly_requested_projects, ids_of_newly_requested_projects_to_be_deleted, projects_table]
    end
  end

  def preprocess_category_field(params_data)
    if params_data && (list = TagListUtils.parse_filter_tag_list(params_data)) && last_term = list[-1]

      category_id, deletion_mode = if last_term[0] < 0
        [last_term[0].abs, true]
      else
        [last_term[0],     false]
      end

      DocumentCountAttributeWorker.perform_in(5, :category, [category_id])

      if last_term[0] && category = Category.where(id: category_id).first
        [category, deletion_mode]
      end
    end
  end

  # PROCESSORS
  def change_projects_field(doc, action, params, preprocessed_data)
    update_projects_retaining_old_projects doc, params[action], preprocessed_data
  end

  def change_recipients_field(doc, action, params, preprocessed_data)
    update_recipients_or_senders_retaining_old_contacts(doc, params[action], :recipients, :set_recipients, preprocessed_data)
  end

  def change_senders_field(doc, action, params, preprocessed_data)
    update_recipients_or_senders_retaining_old_contacts(doc, params[action], :senders, :set_senders, preprocessed_data)
  end

  def change_category_field(doc, _, _, preprocessed_data)
    if preprocessed_data.nil?
      doc.category = nil
    else
      category, deletion_mode = preprocessed_data
      do_update_category(doc, category, deletion_mode)
    end
    true
  end

  def change_boolean_field(doc, action, params, _)
    doc.send("#{action}=", params[action] == '1')
    true
  end

  def change_boolean_field_if_bookable(doc, action, params, _)
    requested_new_value = params[action] == '1'

    new_value = doc.bookable ? requested_new_value : false

    doc.send("#{action}=", new_value)

    true
  end

  def change_tag_field(doc, _, _, preprocessed_data)
    new_tag_set = if preprocessed_data.nil?
      ''
    else
      TagBatchEditingTools.calculate_new_tags_for_document(doc.tags, preprocessed_data[0], preprocessed_data[1])
    end

    @current_library.tag(doc, with: new_tag_set, on: :tags)

    true
  end

  def change_simple_text_field(doc, action, params, _)
    doc.send("#{action}=", params[action])
    true
  end

  def change_simple_text_field_if_bookable(doc, action, params, _)
    if doc.bookable
      doc.send("#{action}=", params[action])
    end
    true
  end

  def change_date_field(doc, action, _params, preprocessed_data)
    doc.send("#{action}=", preprocessed_data)
    true
  end

  def change_time_field(doc, _action, _params, preprocessed_data)
    doc.time_hours   = preprocessed_data[0]
    doc.time_minutes = preprocessed_data[1]
  end
end
