# encoding: utf-8
class PubsController < ApplicationController
  def show
    if @doc = DocumentBase.where(id: params[:id]).first

      unless @doc.secret_access_code_ok?(params[:code])
        redirect_to root_path, alert: 'public_access.wrong_code'._
        return
      end

      unless @doc.can_be_accessed_via_public_link_by_user?(@current_user)
        redirect_to root_path, alert: 'public_access.private_doc'._
        return
      end

      if @current_user_or_adhoc && @current_user_or_adhoc.is_employed_at?(@doc.library)
        context_switch_if_needed @doc.library
        @edit_link = can?(:access_doc_edit_screen, @doc)
      end

      @page_public_mode = true

      render 'docs/show'
    else
      flash[:alert] = 'documents.no_doc_found_on_public_share_link'._
      redirect_to root_path
    end
  end
end
