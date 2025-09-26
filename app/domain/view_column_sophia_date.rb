# {
#   "docs"=>
#     {
#       "f"=>
#         {
#           "document_date"=>
#             {
#               "fr"=>"2014-02-07",
#               "to"=>"2014-02-21"
#             },
#           "imported_at"=>
#             {
#               "fr"=>"2014-02-13",
#               "to"=>"2014-02-14"
#             }
#         }
#     }
# }

class ViewColumnSophiaDate < Wice::Columns::ViewColumn
  include ActionView::Helpers::DateHelper

  def render_filter_internal(params) #:nodoc:
    query1, _, name1, dom_id1  = form_parameter_name_id_and_query(fr: '')
    query2, _, name2, dom_id2  = form_parameter_name_id_and_query(to: '')

    @queris_ids = [[query1, dom_id1], [query2, dom_id2]]

    from_value = params[:fr].is_a?(Date) ? params[:fr].strftime(Wice::Defaults::DATE_FORMAT) : params[:fr]
    to_value   = params[:to].is_a?(Date) ? params[:to].strftime(Wice::Defaults::DATE_FORMAT) : params[:to]

    html1 = text_field_tag(name1, from_value, id: dom_id1, class: 'sophia-date-filter date-control input-small pull-left',  placeholder: 'filters.date_from'._)
    html2 = text_field_tag(name2, to_value,   id: dom_id2, class: 'sophia-date-filter date-control input-small pull-right', placeholder: 'filters.date_to'._)

    %(<div class="date-filter">#{html1}#{html2}</div>)
  end

  def yield_declaration_of_column_filter #:nodoc:
    {
      templates: @queris_ids.collect{|tuple|  tuple[0] },
      ids: @queris_ids.collect{|tuple|  tuple[1] }
    }
  end

  def has_auto_reloading_input?
    false
  end

  def auto_reloading_input_with_negation_checkbox?
    false
  end
end
