# encoding: utf-8
class  Doc::DocumentLinksController < ApplicationController
  include InitDocMixin
  include CheckAccessForAjaxActionMixin

  before_filter :init_parent

  def create
    check_access_for_ajax_action(:link_documents) do
      if params[:link] && doc_id_to_link = params[:link][:target_document_id]
        if @doc.document_already_linked?(doc_id_to_link)
          render json: { resp: 'already' }
        else
          if (doc_to_link = @doc.document_ok_to_link?(doc_id_to_link)) &&
             doc_to_link.is_accessible_for?(@current_user_or_adhoc)

            link = DocumentLink.link @doc, doc_to_link, params[:link][:comment]

            render partial: 'docs/edit/document_link', locals: { linked_document: doc_to_link, link: link, target: false }
          else
            render json: { resp: 'error' }
          end
        end
      end
    end
  end

  def destroy
    check_access_for_ajax_action(:link_documents) do
      init_document_link do |link, _target|
        link.destroy
      end

      render nothing: true
    end
  end

  def update
    check_access_for_ajax_action(:link_documents) do
      init_document_link do |link, target|
        field = target ? :comment : :reverse_comment
        if params[:link] && params[:link][field]
          link.send("#{field}=", params[:link][field])
          link.save
        end
      end
      render nothing: true
    end
  end

  protected

  def init_document_link
    if @doc.is_accessible_for?(@current_user_or_adhoc) &&
       params[:id] &&
       (link = DocumentLink.where(id: params[:id]).first) &&

       if link.target_document_id == @doc.id
         yield link, false
       elsif  link.source_document_id == @doc.id
         yield link, true
       end

    end
  end
end
