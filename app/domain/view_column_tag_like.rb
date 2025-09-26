class ViewColumnTagLike < Wice::Columns::ViewColumn
  def render_filter_internal(params)
    @contains_a_text_input = true
    css_class = 'form-control input-sm tag-like-filter'

    @query, _, parameter_name, @dom_id = form_parameter_name_id_and_query('')
    text_field_tag(parameter_name, (params.blank? ? '' : params), size: 8, id: @dom_id, class: css_class)
  end

  def yield_declaration_of_column_filter
    {
      templates: [@query],
      ids: [@dom_id]
    }
  end
end
