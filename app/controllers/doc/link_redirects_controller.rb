# encoding: utf-8
class  Doc::LinkRedirectsController < ApplicationController
  def create
    from = params[:doc_id]
    to   = params[:link]

    key = get_key(from, to)

    save(key, params[:grid_state_id])

    redirect_to edit_doc_path(params[:link])
  end

  def show
    from = params[:doc_id]
    to   = params[:id]

    key = get_key(to, from)

    redirect_to edit_doc_path(params[:id], grid_state_id: get_grid_state(key))
  end

  private

  KEY = 'links_and_grid_states'

  def get_key(from, to)
    "#{from}-#{to}"
  end

  def init
    session[KEY] ||= {}
  end

  def save(key, grid_state_id)
    init
    session[KEY][key] = grid_state_id
  end

  def get_grid_state(key)
    init
    session[KEY][key]
  end
end
