class InvoicesController < ApplicationController
  before_action :require_login

  def index
    @invoices = current_user.invoices.order(created_at: :desc)
  end
end