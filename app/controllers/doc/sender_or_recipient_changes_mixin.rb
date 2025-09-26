# encoding: utf-8
module Doc::SenderOrRecipientChangesMixin
  def update_recipients_or_senders(parameter_name, doc_setter_method, method_to_get_json_list)
    check_access_for_ajax_action(:assign_contacts) do
      if update_recipients_or_senders_internal(@doc, params[parameter_name], @current_library, doc_setter_method)
        LogWorker.program @current_library, 'edit', subject: @current_user_or_adhoc, _object: @doc
      end

      @doc.calculate_filled_not_filled_and_save

      render json: @doc.send(method_to_get_json_list)
    end
  end

  def update_recipients_or_senders_internal(doc, params_parameter_name, library, doc_setter_method)
    if params_parameter_name

      contact_ids_after = []

      contact_ids_before = if doc_setter_method == :set_recipients
        doc.recipients
      else
        doc.senders
      end.map(&:id)

      all_senders_or_recipients = if list = TagListUtils.parse_filter_tag_list(params_parameter_name)

        contact_ids_after = ids = TagListUtils.take_ids_from_tag_list(list)

        active_relation = library.global_attribute_scope ? Contact : library.contacts

        active_relation.where('contacts.id in (?)', ids).all
      else
        []
      end

      doc.send(doc_setter_method, all_senders_or_recipients)

      DocumentCountAttributeWorker.perform_in(
        1, :contact, (contact_ids_after + contact_ids_before))

      true
    else
      false
    end
  end

  def update_recipients_or_senders_retaining_old_contacts(
                                doc,
                                _params_parameter_name,
                                association,
                                doc_setter_method,
                                preprocessed_data )
    if preprocessed_data.nil?
      doc.send(doc_setter_method, [])
    else

      ids_of_newly_requested_contacts, ids_of_newly_requested_contacts_to_be_deleted, contacts_table = preprocessed_data

      # just in case the same id is present both for adding and deletion, deletion takes precedence
      ids_of_newly_requested_contacts = ids_of_newly_requested_contacts - ids_of_newly_requested_contacts_to_be_deleted

      ids_of_existing_contacts = doc.send(association).pluck('contacts.id')

      ids_to_set = ids_of_newly_requested_contacts - ids_of_existing_contacts

      ids_to_delete = ids_of_existing_contacts & ids_of_newly_requested_contacts_to_be_deleted

      senders_or_recipients_to_add = ids_to_set.map{|id| contacts_table[id] }

      senders_or_recipients_to_remove = ids_to_delete.map{|id| contacts_table[id] }

      senders_or_recipients_to_add.each do |sender_or_recipient_to_add|
        doc.send(association) << sender_or_recipient_to_add
      end

      senders_or_recipients_to_remove.each do |sender_or_recipient_to_remove|
        doc.send(association).delete(sender_or_recipient_to_remove)
      end

    end
  end
end
