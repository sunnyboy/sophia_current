# encoding: utf-8
class  FiltersVisibleChangesController < ApplicationController
  def update
    respond_to do |format|
      format.json do
        if @current_employment

          new_state = params[:state] == '1'

          unless @current_employment.filters_visible == new_state
            @current_employment.filters_visible = new_state
            @current_employment.save
          end
        end

        render json: true
      end
    end
  end
end
