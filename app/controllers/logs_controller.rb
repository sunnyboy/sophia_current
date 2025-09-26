# encoding: utf-8
class LogsController < ApplicationController
  before_filter :authenticate_user!

  def index
    authorize! :view, Event

    @events = initialize_grid(Event,
                              per_page: 200,
                              include: :library,
                              order: 'created_at',
                              order_direction: 'desc',
                              conditions: ['library_id is null or library_id = ?', @current_library.id]
    )
  end
end
