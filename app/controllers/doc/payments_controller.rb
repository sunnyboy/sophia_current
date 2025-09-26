# encoding: utf-8
class  Doc::PaymentsController < ApplicationController
  include InitDocMixin
  include CheckAccessForAjaxActionMixin

  before_filter :init_parent
  before_filter :init_payment, only: [:destroy, :update]

  def create
    check_access_for_ajax_action(:assign_payments) do
      payment = @doc.payments.create
      render partial: 'docs/edit/payment', locals: { payment: payment }
    end
  end

  def destroy
    check_access_for_ajax_action(:assign_payments) do
      if @payment
        @payment.destroy
        @doc.calculate_total_payment_date_amount_and_save

        reindex
      end

      render nothing: true
    end
  end

  def update
    check_access_for_ajax_action(:assign_payments) do
      if params[:payment] && @payment
        @payment.note    = params[:payment][:note]
        @payment.amount  = MoneyParser.parse params[:payment][:amount]
        BetterDateParsing.parse(params[:payment][:paid_on]) do |date|
          @payment.paid_on = date
        end

        @payment.payment_type = if params[:payment][:payment_type_id] && payment_type = @current_library.payment_types.where(id: params[:payment][:payment_type_id]).first
          payment_type
        elsif ! (name = params[:payment][:payment_type]).blank?
          @current_library.payment_types.where(name: name).first || @current_library.payment_types.create(name: name)
        end

        @payment.contact = if params[:payment][:contact_id]
          @current_library.contacts.where(id: params[:payment][:contact_id]).first
        end

        @payment.save

        @doc.calculate_total_payment_date_amount_and_save

        reindex

      end

      # we might have to actually render a partial here in future
      render nothing: true
    end
  end

  protected

  def init_payment
    @payment = @doc.payments.where(id: params[:id]).first if params[:id]
  end

  def reindex
    DocumentIndexerWorker.perform_async(@doc.id, nil, @current_library.id)
  end
end
