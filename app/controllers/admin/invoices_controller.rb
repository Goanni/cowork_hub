class Admin::InvoicesController < ApplicationController
  before_action :require_admin

  def index
    @invoices = Invoice.includes(:user, booking: :workspace).order(created_at: :desc)
  end

  def update
    @invoice = Invoice.find(params[:id])
    
    if @invoice.update(status: "paid", paid_at: Time.current)
      redirect_to admin_invoices_path, notice: "Счет отмечен как оплаченный"
    else
      redirect_to admin_invoices_path, alert: "Не удалось обновить статус счета"
    end
  end
end