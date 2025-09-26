# encoding: utf-8
class AutocompleteContactsController < ApplicationController
  before_filter :authenticate_user!

  include AutocompletionMixin

  def index

    currently_selected_ids = get_currently_selected_ids

    if params[:extra] &&
            (from_list = TagListUtils.parse_filter_tag_list(params[:extra])) &&
            (ids = TagListUtils.take_ids_from_tag_list(from_list)) &&
            ids.size > 0

      contacts = Contact.find_contacts_which_appear_as_recipients_on_docs_where_one_of_a_certain_list_of_sender_contacts_is_present(
        ids, params[:term], currently_selected_ids)

      contacts = contacts.map{ |c| [c.id, c.name, c.name] }

      present_found_objects(contacts, false)
    else

      process_autocompletion_request(
        association_for_library: :contacts,
        fields_to_search:        :name,
        name_field:              :name_with_global,
        value_field:             :name,
        supress_none:            params[:n],
        delete_mode:             params[:d],

        ids_to_exclude:          currently_selected_ids,
        table_to_exclude:        'contacts'
      )

    end
  end
end
