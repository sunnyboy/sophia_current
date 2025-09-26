# encoding: utf-8
module AutocompletionMixin

  def get_currently_selected_ids
    params[:currentVal] &&
      (from_list_current = TagListUtils.parse_filter_tag_list(params[:currentVal])) &&
      (ids_current = TagListUtils.take_ids_from_tag_list(from_list_current)) &&
      ids_current.size > 0 &&
      ids_current
  end

  def sender_or_recipient_autocompletion(which)
    if params[:doc_id] &&
       (doc = DocumentBase.where(id: params[:doc_id]).first) &&
       can?(:assign_contacts, doc)

      process_autocompletion_request(
        association_for_library: :contacts,
        association_for_object:  which,
        fields_to_search:        [:name],
        name_field:              :name_with_global,
        value_field:             :name,
        object:                  doc
      )
      return
    end
    render nothing: true
  end

  DELETE_PREFIX = '- '

  def process_autocompletion_request(
        association_for_library:  nil,
        fields_to_search:         nil,
        name_field:               nil,
        value_field:              nil,
        object:                   nil,
        association_for_object:   nil,
        supress_none:             nil,
        delete_mode:              nil,
        ids_to_exclude:           nil,
        table_to_exclude:         nil
      )

    delete_mode_on = false

    found = if @current_library && params[:term]

      none = 'filters.none'._

      fields_to_search = [fields_to_search] unless fields_to_search.is_a?(Array)

      search_term = params[:term]

      if delete_mode && search_term =~ /^\s*\-+/
        delete_mode_on = true
        search_term = search_term.sub(/^\s*\-+\s*/, '')
      end

      search_term = "%#{search_term}%"

      where_args = [fields_to_search.map { |f| "#{f} like ? " }.join(' or ')] +
                   ([search_term] * fields_to_search.size)

      association_for_library_or_method_to_get_global_attributes = if @current_library.global_attribute_scope
        "#{association_for_library}_with_global"
      else
        association_for_library
      end

      active_relation_for_finding_objects = @current_library
        .send(association_for_library_or_method_to_get_global_attributes)
        .where(where_args)

      if ids_to_exclude && ids_to_exclude.size > 0 && table_to_exclude

        active_relation_for_finding_objects =
          active_relation_for_finding_objects
            .where("`#{table_to_exclude}`.`id` not in (?)", ids_to_exclude)
      end

      if object
        if object.class.reflections[association_for_object].macro == :belongs_to
          if assoc_object = object.send(association_for_object)
            active_relation_for_finding_objects =
              active_relation_for_finding_objects.where("#{association_for_library}.id != ? ", assoc_object.id)
          end
        elsif object.send(association_for_object).count > 0
          object_assoc_ids = object.send(association_for_object).pluck(:id)
          active_relation_for_finding_objects =
            active_relation_for_finding_objects.where("#{association_for_library}.id not in (?) ", object_assoc_ids)
        end
      end

      if object || supress_none
        []
      else
        none.downcase.index(params[:term].downcase) ? [[-1, none, none]] : []
      end +

      active_relation_for_finding_objects.map do |c|
        [c.id, c.send(name_field), c.send(value_field)]
      end
    else
      []
    end

    present_found_objects found, delete_mode_on
  end

  def present_found_objects(found, delete_mode_on)
    found = found.map do |found_object|
      id, value, name = if delete_mode_on
        [
          found_object[0] * -1,
          DELETE_PREFIX + found_object[1],
          DELETE_PREFIX + found_object[2]
        ]
      else
        found_object
      end

      { id: id, value: value, name: name }
    end

    render json: found
  end
end
