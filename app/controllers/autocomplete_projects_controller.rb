# encoding: utf-8
class AutocompleteProjectsController < ApplicationController
  before_filter :authenticate_user!

  include AutocompletionMixin

  def index

    currently_selected_ids = get_currently_selected_ids

    object, value_field = if params[:doc_id] &&
              (doc = DocumentBase.where(id: params[:doc_id]).first) &&
              can?(:assign_projects, doc)

      [doc, :code_and_name]
    else
      [nil, :code_or_name]
    end

    process_autocompletion_request(
      association_for_library: :projects,
      association_for_object:  :projects,
      fields_to_search:        [:code, :name],
      name_field:              :code_and_name_with_global,
      value_field:             value_field,
      object:                  object,
      supress_none:            params[:n],
      delete_mode:             params[:d],

      ids_to_exclude:          currently_selected_ids,
      table_to_exclude:        'projects'
    )
  end
end
