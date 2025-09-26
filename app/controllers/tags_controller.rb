# encoding: utf-8
# global: for the filter on the doc search page
# for a document: editing a document

# routes:
#
#   resources :tags
#
#   resources :docs do
#     resources :tags
#   end

class TagsController < ApplicationController
  before_filter :authenticate_user!

  before_filter :init_parent

  include AutocompletionMixin

  def index
    none_fragment = []

    delete_mode = params[:d]

    currently_selected_ids = get_currently_selected_ids

    found_tags = if term = params['term']

      if delete_mode && term =~ /^\s*\-+/
        delete_mode_on = true
        term = term.sub(/^\s*\-+\s*/, '')
      end

      opts = ['taggings.tagger_id = ? and name like ? ', @current_library.id, "%#{term}%"]

      if currently_selected_ids && currently_selected_ids.size > 0
        opts[0] << ' and tags.id not in (?)'
        opts    << currently_selected_ids
      end

      tags = ActsAsTaggableOn::Tag
               .includes(:taggings)
               .where(opts)
               .all

      if @doc
        tags = tags - @doc.tags.to_a
      elsif !params[:n]
        none = 'filters.none'._
        none_fragment = [{ id: -1, name: none, value: none }]
      end

      tags

    else
      []
    end

    found_tag_ids_and_values = found_tags.map { |ft| [ft.id, ft.name] }

    if delete_mode_on
      found_tag_ids_and_values = found_tag_ids_and_values.map { |t| [t[0], '- ' + t[1]] }
    end

    as_tag_list = none_fragment + found_tag_ids_and_values.map { |t| { id: t[0], name: t[1], value: t[1] } }

    render json: as_tag_list
  end

  protected

  def init_parent
    @doc = DocumentBase.where(id: params[:doc_id]).first if params[:doc_id]
  end
end
