class Admin::BookingsController < ApplicationController
  before_action :require_admin

  def index
    @bookings = Booking.includes(:user, :workspace).order(created_at: :desc)
  end

  def update
    @booking = Booking.find(params[:id])
    
    if @booking.update(status: params[:status])
      # Записываем изменение в историю
      BookingStatusHistory.create!(booking: @booking, status: @booking.status, changed_at: Time.current)
      redirect_to admin_bookings_path, notice: "Статус брони обновлен"
    else
      redirect_to admin_bookings_path, alert: "Не удалось обновить статус"
    end
  end
end