# encoding: utf-8
class SavedQueryDecorator < Draper::Decorator
  delegate_all

  # returns the name for the sharing tab of the SQ
  def name_for_tabset_sharing
    share_number = source.saved_query_shares.explicit.count
    'saved_queries.tabset.sharing'._ + (share_number > 0 ? " (#{share_number})" : '')
  end

  # returns the name for the SQ, to be used in the first tab
  def name_for_tabset(free_mode)
    'saved_queries.tabset.query'._ + ': ' + h.h(source.name) + ' (' +
      source.count.to_s + ' ' + 'saved_queries.docs'._ + ') / ' +
      (free_mode ? 'saved_queries.free'._ : 'saved_queries.strict'._)
  end

  def all_filter_names
    dates  = SavedQuery::DATE_FIELDS_REVERSED.to_a.map { |_, str| str.keys }

    ranges = SavedQuery::RANGE_FIELDS_REVERSED.to_a.map { |_, str| str.keys }

    SavedQuery::TAG_BASED_FIELDS_REVERSED.keys + SavedQuery::SIMPLE_SQ_FIELDS_REVERSED.keys +
      SavedQuery::BOOLEAN_SQ_FIELDS_REVERSED.keys +
      dates.flatten + dates + ranges.flatten +
      ranges
  end

  def calculate_all_filter_modifications!
    @filter_modifications = {}
    all_filter_names.each do |filter|
      @filter_modifications[filter] = calculate_filter_modified(filter)
    end
  end

  # Returns true/false if a filter has been modified
  def filter_modified?(filter)
    calculate_all_filter_modifications! if @filter_modifications.nil?
    if @filter_modifications.key?(filter)
      @filter_modifications[filter]
    else
      fail 'no such filter'
    end
  end

  # Returns true if any filter has been modified
  def modified?
    calculate_all_filter_modifications! if @filter_modifications.nil?
    @filter_modifications.values.any? { |modified| modified }
  end

  # returns params with params for one filter reverted to the SQ original
  # filter can be:
  #   *   :from
  #   *   :to
  #   *   :public_name
  #   *   [:date_from, :date_to]
  #   *   # :projects
  #   *   # :categories
  #   *   [:imported_at_from, :imported_at_to]
  def reset_params_for(filter, params)
    if filter.is_a?(Array)
      return filter.inject(params) do |parameters, filt|
        reset_params_for(filt, parameters)
      end
    end

    # deep clone :)
    modified_params = Marshal.load(Marshal.dump(params))

    path = param_path_for(filter)

    current_params = modified_params

    prev_params = nil
    path.each do |key|
      unless current_params.key?(key)
        current_params[key] = HashWithIndifferentAccess.new
      end

      prev_params, current_params = current_params, current_params[key]
    end

    original_value = if SavedQuery::TAG_BASED_FIELDS_REVERSED.key?(filter)
      source.complete_json_struct_for_tag_based_field(filter)
    else
      v = source.send(filter)
      if SavedQuery::BOOLEAN_SQ_FIELDS_REVERSED.key?(filter)
        if v.nil?
          ''
        elsif v
          ['t']
        else
          ['f']
        end
      else
        v
      end
    end

    prev_params[path[-1]] = original_value

    modified_params
  end

  def delete_or_revoke_button
    if h.can?(:delete_saved_query, source) || (sq_share = source.share_for(h.current_user_or_adhoc)) && h.can?(:revoke_saved_query_share, sq_share)
      h.link_to(
        h.content_tag(:i, '', class: 'icon-trash icon-white') + ' ' + 'delete_small'._,
        h.saved_query_path(source),
        class: 'btn btn-small btn-danger delete-sq-button',
        method: :delete,
        confirm: 'saved_queries.delete_confirm'._(name: source.name)
      )
    end
  end

  def info(share = nil)
    '<span class="field-title count">' +
      'saved_queries.documents'._ +
      "</span>#{source.count}<br/>" +

      if share
        '<span class="field-title count">' +
          'saved_queries.visible_to_you'._ +
          "</span>#{share.count}<br/>"
      else
        ''
      end +

      if h.current_user && (share = source.share_for(h.current_user)) && !share.share_owner?(h.current_user)
          '<span class="shared-sq"><span class="field-title">' +
            'saved_query_shares.shared_to_you_short'._ +
            '</span>' +
            share.share_owner.name + '</span>'
      else
        ''
      end +

      if source.category_tags_present?
        h.render_readonly_tags(source.category_tags) +
          '<div class="clear"></div>'.html_safe
      else
        ''
      end +

      '<hr/>' +

      fields_description +

      if source.document_exceptions_present?
        '<br/>' \
          '<span class="field-title">' +
          'saved_queries.documents_excluded'._ +
          '</span>' +
          source.count_of_excluded_documents.to_s
      else
        ''
      end
  end

  def fields_description
    SavedQuery::ALL_FIELDS_LIST.map do |meth|
      description_of_one_field meth
    end.compact.join('<br/>')
  end

  private

  # info
  #     ->  description_of_one_field
  def description_of_one_field(filter)
    connector = 'or'._

    val_to_display = if SavedQuery::DATE_FIELDS_SET.include?(filter)

      if val = source.send(filter)
        val.is_a?(Date) ? h.render_date(val) : val
      end

    elsif SavedQuery::RANGE_FIELDS_SET.include?(filter)

      if val = source.send(filter)
        val.to_f.to_s
      end

    elsif SavedQuery::SIMPLE_SQ_FIELDS_REVERSED.key?(filter)

      source.send(filter)

    elsif SavedQuery::BOOLEAN_SQ_FIELDS_REVERSED.key?(filter)

      source.send(filter) ? '__yes'._ : '__no'._

    elsif SavedQuery::TAG_BASED_FIELDS_REVERSED.key?(filter)

      if (tag_list = source.complete_tag_list_for_tag_based_field(filter)) && !tag_list.empty?

        tag_list.map do |id, tag|
          css_class = if id == -1
            'tag-none'
          elsif id.nil?
            'tag-free'
          else
            'tag-with-id'
          end

          %(<span class="#{css_class}">#{tag}</span>)
        end.to_sentence(
          last_word_connector: ', ' + connector + ' ',
          two_words_connector: ' ' + connector + ' '
        )

      end
    end

    if val_to_display
      suffix = get_description_suffix filter
      '<span class="field-title">' + "saved_query.field.#{filter}"._ + ":</span> #{val_to_display}#{suffix}"
    end
  end

  def get_description_suffix(filter)
    filter == :size_from || filter == :size_to ? ' KB' : ''
  end

  # filter_modified?
  #    -> calculate_filter_modified
  #       -> extract_param
  #          -> param_path_for

  def calculate_filter_modified(filter)
    if filter.is_a?(Array)
      filter.any? { |one_filter| filter_modified?(one_filter) }
    else

      current_form_value_raw = extract_param(filter)

      query_value = source.send(filter)

      term1, term2 = if SavedQuery::DATE_FIELDS_SET.include?(filter)

        if current_form_value_raw.class == ActiveSupport::TimeWithZone
          current_form_value_raw = current_form_value_raw.to_date
        end

        [current_form_value_raw.to_s, query_value.to_s]

      elsif SavedQuery::RANGE_FIELDS_SET.include?(filter)

        [current_form_value_raw.to_f.to_s, query_value.to_f.to_s]

      elsif SavedQuery::SIMPLE_SQ_FIELDS_REVERSED.key?(filter)

        [current_form_value_raw, query_value]

      elsif SavedQuery::BOOLEAN_SQ_FIELDS_REVERSED.key?(filter)

        _current_form_value_raw = case current_form_value_raw
        when ['t'] then  true
        when ['f'] then  false
        end

        [_current_form_value_raw, query_value]

      elsif SavedQuery::TAG_BASED_FIELDS_REVERSED.key?(filter)

        query_value = source.complete_json_struct_for_tag_based_field(filter)

        [TagListUtils::TagList.new(query_value), TagListUtils::TagList.new(current_form_value_raw)]

      else
        fail 'filter'
      end

      term1 != term2

    end
  end

  def extract_param(filter)
    path = param_path_for(filter)

    current_filter = h.params

    path.each do |key|
      if current_filter.key?(key)
        current_filter = current_filter[key]
      else
        return nil
      end
    end

    if current_filter.is_a?(Array) && !SavedQuery::BOOLEAN_SQ_FIELDS_REVERSED.key?(filter)
      current_filter = current_filter.map { |e| e == SavedQuery::NULL ? e : e.to_i }
    end
    # puts "  -- extract_param #{filter}: #{current_filter.inspect}"

    current_filter
  end

  # from:             [:docs, :f, "senders_documents.name"]
  # to:               [:docs, :f, "contacts.name"]
  # public_name:      [:docs, :f, "public_name"]
  # date_from:        [:docs, :f, "document_date", "fr"]
  # date_to:          [:docs, :f, "document_date", "to"]
  # projects:         [:docs, :f, "documents_projects.project_id"]
  # categories:       [:docs, :f, "category_id"]
  # imported_at_from: [:docs, :f, "imported_at", "fr"]
  # imported_at_to:   [:docs, :f, "imported_at", "to"]
  def param_path_for(filter)
    res = if filter.is_a?(Array)
      filter.map { |one_filter| param_path_for(one_filter) }
    else
      [:docs, :f].tap do |path|
        if SavedQuery::SIMPLE_SQ_FIELDS_REVERSED.key?(filter)
          path << SavedQuery::SIMPLE_SQ_FIELDS_REVERSED[filter]

        elsif SavedQuery::BOOLEAN_SQ_FIELDS_REVERSED.key?(filter)
          path << SavedQuery::BOOLEAN_SQ_FIELDS_REVERSED[filter]

        elsif SavedQuery::TAG_BASED_FIELDS_REVERSED.key?(filter)
          path << SavedQuery::TAG_BASED_FIELDS_REVERSED[filter]

        else
          SavedQuery::RANGE_AND_DATE_FIELDS_REVERSED.keys.each do |key|
            if SavedQuery::RANGE_AND_DATE_FIELDS_REVERSED[key].key?(filter)
              path << key
              path << SavedQuery::RANGE_AND_DATE_FIELDS_REVERSED[key][filter]
            end
          end

        end
      end
    end

    res
  end
end
