# encoding: utf-8
class StatsController < ApplicationController
  before_filter :init_object
  before_filter :authenticate_user_or_ad_hoc!

  def show
    @gs.enter_navigation
    @st = StatisticsCalculator.new(@gs)

    render layout: false
  end

  protected

  def init_object
    @gs = GridState.where(id: params[:grid_state_id]).find(:first)
  end
end
