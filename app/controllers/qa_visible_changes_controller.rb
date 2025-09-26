# encoding: utf-8
class  QaVisibleChangesController < ApplicationController
  def update
    respond_to do |format|
      format.json do
        if @current_employment

          new_state = params[:state] == '1'

          @current_employment.update_qa_visibility! new_state

        end

        render json: true
      end
    end
  end
end
