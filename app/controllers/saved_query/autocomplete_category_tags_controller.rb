# encoding: utf-8
class  SavedQuery::AutocompleteCategoryTagsController < ApplicationController
  include SavedQuery::SqInitMixin

  before_filter :authenticate_user!
  before_filter :init_saved_query

  def index
    authorize! :modify_saved_query, @sq

    found_tags = if term = params['term']

      tags = ActsAsTaggableOn::Tag
             .includes(:taggings)
             .where(['taggings.tagger_id = ? and name like ? ', @current_library.id, "#{term}%"]).all

      if @sq
        tags = tags - @sq.category_tags.to_a
      end

      tags

    else
      []
    end

    as_tag_list = found_tags.map { |t| { id: t.id, name: t.name, value: t.name } }

    render json: as_tag_list
  end
end
