class  Doc::DocumentAmountsController < ApplicationController
  include InitDocMixin
  include CheckAccessForAjaxActionMixin

  before_filter :init_parent
  before_filter :init_document_amount, only: [:destroy, :update]

  def create
    check_access_for_ajax_action(:assign_document_amounts) do
      document_amount = @doc.document_amounts.create
      render partial: 'docs/edit/document_amount', locals: {document_amount: document_amount}
    end
  end

  def destroy
    check_access_for_ajax_action(:assign_document_amounts) do
      projects_changed = if @document_amount
        @document_amount.cleanup!
        @document_amount.destroy.tap do
          @doc.calculate_total_amount_brutto_and_total_amount_netto_and_save
        end

        reindex
      end

      render partial: 'docs/edit/readonly_projects', layout: nil
    end
  end

  def update
    check_access_for_ajax_action(:assign_document_amounts) do
      if params[:document_amount] && @document_amount
        @document_amount.amount      = MoneyParser.parse params[:document_amount][:amount]
        @document_amount.vat         = MoneyParser.parse params[:document_amount][:vat]
        @document_amount.netto       = MoneyParser.parse params[:document_amount][:netto]

        @document_amount.description = params[:document_amount][:description]

        if can?(:edit_document_amount_note, @doc)
          @document_amount.note = params[:document_amount][:note]
        end

        manage_projects = @document_amount.update_project params[:document_amount][:project_id]

        projects_changed = if @document_amount.save
          @doc.calculate_total_amount_brutto_and_total_amount_netto_and_save
          manage_projects.()
        end

        reindex
      end

      render partial: 'docs/edit/readonly_projects', layout: nil
    end
  end

  protected

  def init_document_amount
    @document_amount = @doc.document_amounts.where(id: params[:id]).first if params[:id]
  end

  def reindex
    DocumentIndexerWorker.perform_async(@doc.id, nil, @current_library.id)
  end
end
